[CmdletBinding()]
param(
    [string]$ConfigurePath = "external\ser2net\configure.ac",
    [string]$EventName = $env:GITHUB_EVENT_NAME,
    [string]$RefType = $env:GITHUB_REF_TYPE,
    [string]$RefName = $env:GITHUB_REF_NAME,
    [string]$PublishRelease = $env:REQUESTED_PUBLISH_RELEASE,
    [string]$RequestedReleaseTag = $env:REQUESTED_RELEASE_TAG,
    [string]$GitHubOutputPath = $env:GITHUB_OUTPUT
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$configure = Get-Content -LiteralPath $ConfigurePath -Raw
if ($configure -notmatch 'AC_INIT\(\[ser2net\],\[(?<version>[^\]]+)\]') {
    throw "Unable to read ser2net version from $ConfigurePath"
}

$version = $Matches.version
if ($version -notmatch '^\d+\.\d+\.\d+(?:\.\d+)?$') {
    throw "Package version '$version' is not compatible with .NET and Inno Setup version metadata."
}

$expectedTag = "v$version-win64"
$shouldPublish = $false
$releaseTag = ""

if ($EventName -eq "push" -and $RefType -eq "tag") {
    $shouldPublish = $true
    $releaseTag = $RefName
} elseif ($EventName -eq "workflow_dispatch" -and $PublishRelease -eq "true") {
    $shouldPublish = $true
    $releaseTag = $RequestedReleaseTag.Trim()
}

if ($shouldPublish -and $releaseTag -ne $expectedTag) {
    throw "Release tag '$releaseTag' does not match package version '$version'. Expected '$expectedTag'."
}

$outputs = [ordered]@{
    value           = $version
    expected_tag    = $expectedTag
    release_tag     = $releaseTag
    publish_release = $shouldPublish.ToString().ToLowerInvariant()
}

if (-not [string]::IsNullOrWhiteSpace($GitHubOutputPath)) {
    $outputLines = foreach ($entry in $outputs.GetEnumerator()) {
        "$($entry.Key)=$($entry.Value)"
    }
    Add-Content -LiteralPath $GitHubOutputPath -Value $outputLines -Encoding utf8
}

[pscustomobject]$outputs
