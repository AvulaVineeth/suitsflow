"""Exercise child-process credential isolation with a fake AWS executable only."""

import os
import shutil
import subprocess
import sys
from pathlib import Path

import pytest


@pytest.mark.parametrize(
    ("account", "arn", "success"),
    [
        ("222222222222", "arn:aws:iam::222222222222:user/suitsflow-developer", True),
        ("111111111111", "arn:aws:iam::111111111111:user/other", False),
        ("222222222222", "arn:aws:iam::222222222222:root", False),
    ],
)
def test_project_wrapper_isolates_credentials_and_checks_identity(tmp_path, account, arn, success):
    pwsh = shutil.which("pwsh")
    if pwsh is None:
        pytest.skip("PowerShell 7 is required for the project wrapper test")
    scripts = tmp_path / "scripts"
    scripts.mkdir()
    wrapper = scripts / "Invoke-SuitsFlowAws.ps1"
    shutil.copyfile(Path(__file__).parents[1] / "scripts" / wrapper.name, wrapper)
    # Python stands in for aws.exe: `aws sts ...` executes this local `sts` file.
    (tmp_path / "sts").write_text(
        "import os, json\n"
        "from pathlib import Path\n"
        "assert 'AWS_ACCESS_KEY_ID' not in os.environ\n"
        "assert 'AWS_SECRET_ACCESS_KEY' not in os.environ\n"
        "assert 'AWS_ENDPOINT_URL' not in os.environ\n"
        "assert os.environ['AWS_PROFILE'] == 'suitsflow-personal'\n"
        "assert Path(os.environ['AWS_CONFIG_FILE']) == Path.cwd() / '.local/aws/config'\n"
        "assert Path(os.environ['AWS_SHARED_CREDENTIALS_FILE']) == "
        "Path.cwd() / '.local/aws/credentials'\n"
        "assert Path(os.environ['AWS_LOGIN_CACHE_DIRECTORY']) == "
        "Path.cwd() / '.local/aws/login-cache'\n"
        "assert os.environ['AWS_EC2_METADATA_DISABLED'] == 'true'\n"
        "assert os.environ['AWS_REGION'] == 'us-east-1'\n"
        f"print(json.dumps({{'Account': {account!r}, 'Arn': {arn!r}}}))\n",
        encoding="utf-8",
    )
    harness = tmp_path / "test.ps1"
    harness.write_text(
        "param([string]$Action)\n"
        "function Get-Command { param([string]$Name, [string]$ErrorAction)\n"
        "  if ($Name -ne 'aws') { throw 'Unexpected executable requested' }\n"
        "  return [pscustomobject]@{Source=$env:SUITSFLOW_TEST_PYTHON}\n"
        "}\n"
        "& (Join-Path $PSScriptRoot 'scripts/Invoke-SuitsFlowAws.ps1') -Action $Action\n"
        "if (-not $?) { exit 1 }\n",
        encoding="utf-8",
    )
    environment = dict(os.environ)
    environment.update(
        SUITSFLOW_TEST_PYTHON=sys.executable,
        AWS_ACCESS_KEY_ID="fake-inherited-key",
        AWS_SECRET_ACCESS_KEY="fake-inherited-secret",
        AWS_PROFILE="company-sentinel",
        AWS_ENDPOINT_URL="https://invalid.example",
    )
    setup = subprocess.run(
        [pwsh, "-NoProfile", "-File", str(harness), "Setup"],
        env=environment,
        capture_output=True,
        text=True,
        timeout=30,
    )
    assert setup.returncode == 0, setup.stderr
    (tmp_path / ".local/aws/account-id").write_text("222222222222\n", encoding="ascii")
    identity = subprocess.run(
        [pwsh, "-NoProfile", "-File", str(harness), "Identity"],
        env=environment,
        capture_output=True,
        text=True,
        timeout=30,
    )
    assert (identity.returncode == 0) is success, identity.stdout + identity.stderr
    assert "fake-inherited-secret" not in identity.stdout + identity.stderr
    assert environment["AWS_PROFILE"] == "company-sentinel"
