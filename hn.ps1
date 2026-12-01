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
        $suffix = "(no link)"
    }
    else {
        $suffix = ""
    }
    Write-Host "$($Number). $($story.title) by $($story.by) with $($story.score) score $($suffix)"
}

#stories array
$stories = @()

#defining counter
$i = 1

#input validation and breaking
while ($true) {
    $answer = Read-Host "Enter a character or type q to end the program"
    if ($answer -eq "q") {
        break
    }
    else {
        #looping to get 10 stories
        foreach ($id in $ids[0..9]) {
            #getting the story and displaying it
            $s = Get-Story -Id $id
            Show-Story -Story $s -Number $i
            $stories += $s
            $i++
        }
        # Asking the user for their article of choice
        $storyNum = [int](Read-Host "Enter a story number to open (1-10)")

        $chosenID = "https://news.ycombinator.com/item?id=$id"
        
        #Making it open to the correct URL when selected
        if ($storyNum -ge 1 -and $storyNum -le $stories.count) {
            $chosen = $stories[$storyNum-1]
            if ($suffix -eq "no link" ) {
                Start-Process $chosenID
            }
            else {
                Start-Process $chosen.url
            }
        }
        else {
            Write-Host "Enter a number between 1 - $($stories.count)"
        }
    }
}


