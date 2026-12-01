# Store the base URL in a variable
$baseURL = "https://hacker-news.firebaseio.com/v0"
$ids = Invoke-RestMethod "https://hacker-news.firebaseio.com/v0/topstories.json"

#get story function to take the ID and return the story object
function Get-Story {
    param(
        [int]$id
    )
    return Invoke-RestMethod "$baseURL/item/$id.json"
}

#show story function to print the one line summary 
function Show-Story {
    param (
        $story,
        [int]$Number
    )
    if ($null -eq $story.url ) {
        Write-Host "No Link Found!"
    }
    else {
        Write-Host "Link Found"
    }
    return Write-Host "$($Number). $($story.title) by $($story.by) with $($story.score) score"
}

$i = 1
#looping to get 10 stories
foreach ($id in $ids[0..9]) {
    #getting the story and displaying it
    $s = Get-Story -Id $id
    Show-Story -Story $s -Number $i
    $i++
}

