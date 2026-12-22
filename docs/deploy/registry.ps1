<#PSScriptInfo
.VERSION 1.3.1
.GUID 503f30e0-edc9-4ae7-abed-62da0a01c57e
.AUTHOR Black Duck
.COPYRIGHT Copyright 2025 Black Duck Software, Inc. All rights reserved.
.DESCRIPTION 
If you are logged in to both the Black Duck container registry and your
private registry, you can use the script below to pull, tag, and push all
Black Duck container images associated with the Software Risk Manager
chart version in this repository.
#>
param (
	[Parameter(Mandatory=$true)][string] $myPrivateRegistryPrefix
)

$ErrorActionPreference = 'Stop'
Set-PSDebug -Strict

if (-not $myPrivateRegistryPrefix.EndsWith('/')) { $myPrivateRegistryPrefix="$myPrivateRegistryPrefix/" }

'codedx/codedx-tomcat:v2026.12.0',
'codedx/codedx-tools:v2026.12.0',
'codedx/codedx-prepare:v2.21.0',
'codedx/codedx-newanalysis:v2.21.0',
'codedx/codedx-results:v2.21.0',
'codedx/codedx-tool-service:v2.21.0',
'codedx/codedx-cleanup:v2.21.0',
'codedx/codedx-mariadb:v1.42.1',
'bitnami/minio:2025.7.23-debian-12-r5',
'argoproj/workflow-controller:v3.7.11',
'argoproj/argoexec:v3.7.11',
'cache-service:2026.9.0',
'common-infra:2026.9.0',
'scan-service:2026.9.0',
'scan-service-migration:2026.9.0',
'storage-service:2026.9.0',
'storage-service-migration:2026.9.0',
'job-runner:2026.9.0' | ForEach-Object {

	docker pull --platform 'linux/amd64' "repo.blackduck.com/containers/$_"
	if($LASTEXITCODE -ne 0){throw "$_ pull failed"} 

	docker tag "repo.blackduck.com/containers/$_" "$myPrivateRegistryPrefix$_"
	if($LASTEXITCODE -ne 0){throw "$_ tag failed"} 

	docker push --platform 'linux/amd64' "$myPrivateRegistryPrefix$_"
	if($LASTEXITCODE -ne 0){throw "$_ push failed"} 
}
