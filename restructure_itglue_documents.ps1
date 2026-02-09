# =================================================================
# Name: restructure_itglue_documents.ps1
# Version: 1.1
# Goal: Restructure ITGlue documents to /ORGANIZATION/FILENAME.ext
# Features: Link rewriting in HTML files and attachment mapping.
# https://github.com/rubenbolink
# =================================================================

$csvPath = "documents.csv"
$sourceAttachmentsBase = "attachments/documents"
$targetBase = "documents_restructured"

if (!(Test-Path $targetBase)) { New-Item -ItemType Directory -Path $targetBase }

function Sanitize-Name($name) {
    return $name -replace '[\\/:*?"<>|]', '_'
}

Write-Host "Loading documents.csv..." -ForegroundColor Cyan
$documents = Import-Csv -Path $csvPath -Delimiter ','

$attachmentMap = @{}

Write-Host "Phase 1: Copying physical files and building mapping..." -ForegroundColor Yellow

foreach ($doc in $documents) {
    if ($doc.archived -eq "yes") { continue }

    $orgName = Sanitize-Name $doc.organization
    $docName = Sanitize-Name $doc.name
    $docId = $doc.id
    
    $orgFolder = Join-Path $targetBase $orgName
    $attachFolder = Join-Path $orgFolder "attachments"
    
    if (!(Test-Path $orgFolder)) { New-Item -ItemType Directory -Path $orgFolder }
    if (!(Test-Path $attachFolder)) { New-Item -ItemType Directory -Path $attachFolder }

    $sourceDir = Join-Path $sourceAttachmentsBase $docId
    
    if (Test-Path $sourceDir) {
        $files = Get-ChildItem -Path $sourceDir
        foreach ($file in $files) {
            $extension = $file.Extension
            $newFileName = "$docName$extension"
            $destPath = Join-Path $attachFolder $newFileName
            
            Copy-Item -Path $file.FullName -Destination $destPath -Force
            
            $attachmentMap[$docId] = "attachments/$newFileName"
        }
    }
}

Write-Host "Phase 2: Generating HTML files and rewriting links..." -ForegroundColor Yellow

foreach ($doc in $documents) {
    if ($doc.archived -eq "yes") { continue }

    $orgName = Sanitize-Name $doc.organization
    $docName = Sanitize-Name $doc.name
    $content = $doc.content
    
    if (-not [string]::IsNullOrWhiteSpace($content)) {
        $orgFolder = Join-Path $targetBase $orgName
        $htmlFilePath = Join-Path $orgFolder "$docName.html"
        
        foreach ($id in $attachmentMap.Keys) {
            $oldPathPart = "/documents/$id/"
            $newPathPart = $attachmentMap[$id]
            
            if ($content.Contains($oldPathPart)) {
                $content = $content.Replace($oldPathPart, $newPathPart)
            }
            
            $content = $content -replace "(/)documents/$id", $newPathPart
        }

        $content | Out-File -FilePath $htmlFilePath -Encoding utf8
    }
}

Write-Host "Process complete! Files are located in: $targetBase" -ForegroundColor Green