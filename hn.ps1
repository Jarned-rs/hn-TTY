#count variable to select how many stories you want
param (
    [ValidateRange(1,30)]
    [int]$count = 10
)
# Store the base URL in a variable
$baseURL = "https://hacker-news.firebaseio.com/v0"

#network checks
try {
    $ids = Invoke-RestMethod "https://hacker-news.firebaseio.com/v0/topstories.json" -ErrorAction Stop -TimeoutSec 10
}
catch {
    Write-Host "Couldn't reach the HackerNews API. Check your connection"
    return
}


#get story function to take the ID and return the story object
function Get-Story {
    param(
        [int]$id
    )
    try {
        return Invoke-RestMethod "$baseURL/item/$id.json" -ErrorAction Stop -TimeoutSec 10
    }
    catch {
        return $null
    }
}

#show story function to print the one line summary 
function Show-Story {
    param (
        $story,
        [int]$Number
    )
    if ($null -eq $story.url ) {
        $suffix = "(no link)"
    }
    else {
        $suffix = ""
    }


    #adding colour to make it look good
    Write-Host $Number -ForegroundColor Cyan -NoNewline
    Write-Host ". $($story.title) " -NoNewline
    Write-Host "by $($story.by) with $($story.score) score " -ForegroundColor DarkGray -NoNewline
    if ($suffix) {
        Write-Host $suffix -ForegroundColor Yellow -NoNewline
        Write-Host ""
    }
    else {
        Write-Host ""
    }
}


#show all stories function to clear and redraw the stories
function Show-AllStories {
    param (
        $stories
    )
    Clear-Host
    Write-Host "Hacker News : Top Stories" -ForegroundColor DarkGreen
    #defining counter
    $i = 1
    foreach ($s in $stories) {
        Show-Story -Story $s -Number $i
        $i++
    }
    
}

#stories array
$stories = @()



#getting the initial 10 stories
#looping to get 10 stories
foreach ($id in $ids[0..($count -1)]) {
    #getting the story and displaying it
    $s = Get-Story -Id $id
    if ($null -eq $s) {
        continue
    }
    else {
        $stories += $s
    }

}

#showing the stories
Show-AllStories -stories $stories

#input validation and breaking
while ($true) {
    # Asking the user for their article of choice
    $storyNum = (Read-Host "Enter a story number to open (1-$($stories.count)) or type q to quit")
    #input validation and quit option
    if ($storyNum -eq "q") {
        break
    }
    try {
        $storynum = [int]$storyNum
    }
    catch {
        Write-Host "Please type a number or q"
        continue
    }

    #Making it open to the correct URL when selected
    if ($storyNum -ge 1 -and $storyNum -le $stories.count) {
        $chosen = $stories[$storyNum - 1]
        if ($null -eq $chosen.url ) {
            Start-Process "https://news.ycombinator.com/item?id=$($chosen.id)"
        }
        else {
            Start-Process $chosen.url
            
        }
    Show-AllStories -stories $stories
    }
    else {
        Write-Host "Enter a number between 1 - $($stories.count)" 
    }
}
