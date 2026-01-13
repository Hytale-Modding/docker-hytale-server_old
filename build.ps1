Add-Type -assembly "system.io.compression.filesystem"

$baseTag = "ghcr.io/upcraftlp/hytale-server"

$installPath = "$env:APPDATA/Hytale/install/release/package/game/latest"
$cachePath = ".cache"

if(Test-Path -Path $cachePath) {
    Remove-Item -LiteralPath $cachePath -Recurse -Force
}

New-Item -ItemType Directory $cachePath

Copy-Item $installPath/Server -Destination $cachePath -Recurse
Copy-Item $installPath/Assets.zip -Destination $cachePath

# delete aot cache since we cannot use this and are going to create our own anyway
Remove-Item "$cachePath/Server/HytaleServer.aot"

$jar = [io.compression.zipfile]::OpenRead("$cachePath/Server/HytaleServer.jar")
$file = $jar.Entries | Where-Object { $_.FullName -eq "META-INF/MANIFEST.MF"}

$stream = $file.Open()

$reader = New-Object IO.StreamReader($stream)
$jarManifest = $reader.ReadToEnd() | ConvertFrom-StringData -Delimiter ":"

$reader.Close()
$stream.Close()
$jar.Dispose()

$channel = $jarManifest["Implementation-Branch"].Replace("/", "_")
$version = $jarManifest["Implementation-Version"]
$revision = $jarManifest["Implementation-Revision-Id"]

$tags = New-Object System.Collections.Generic.List[string]

if ($channel -eq "release") {
    $tags.Add("latest")
}

$tags.Add($channel)
$tags.Add("${channel}-${version}")
$tags.Add("${channel}-${revision}")

$tags = $tags.ToArray() | ForEach-Object { "${baseTag}:$_" }

$imageTags = $tags | ForEach-Object { "--tag=$_" }
&docker buildx build $imageTags "."

# print the tags
"Tagged as:"
$tags | ForEach-Object { "`t$_" }
