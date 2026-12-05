#count variable to select how many stories you want
param (
    [ValidateRange(1, 30)]
    [int]$count = 10,
    #type variable to select the types of stories the user wants to see
    [ValidateSet("top", "new", "best")]
    [string]$Type = "top"
)
$endpoints = @{top = "topstories"; new = "newstories"; best = "beststories" }

# Store the base URL in a variable
$baseURL = "https://hacker-news.firebaseio.com/v0"

#adding a storage file for fav articles
$favFile = Join-Path $PSScriptRoot "favourites.json"

#network checks
try {
    $ids = Invoke-RestMethod "$baseURL/$($endpoints[$type]).json" -ErrorAction Stop -TimeoutSec 10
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

#get age function to be able to see when an article was posted
function Get-Age {
    param (
        [long]$UnixTime
    )
    $posted = [System.DateTimeOffset]::FromUnixTimeSeconds($UnixTime)
    $age = [System.DateTimeOffset]::UtcNow - $posted
    if ($age.TotalMinutes -lt 60) {
        return "$([System.Math]::Floor($age.TotalMinutes))mins ago"
    }
    elseif ($age.TotalHours -lt 24) {
        return "$([System.Math]::Floor($age.TotalHours))hrs ago"
    }
    else {
        return "$([System.Math]::Floor($age.TotalDays))d ago"
    }

}

#get favourites function to fetch your favourites
function Get-Favourites {
    if (-not (Test-Path $favFile)) {
        return @()
    }
    try {
        $text = Get-Content -Path $favFile -Raw -ErrorAction Stop
        if ([string]::IsNullOrWhiteSpace($text)) {
            return @()
        }
        return @($text | ConvertFrom-Json)
    }
    catch {
        return @()
    }
}

#save favourites function to be able to save articles
function Save-Favourites {
    param(
        $favs
    )
    try {
        $json = ConvertTo-Json -InputObject $favs
        Set-Content -Path $favFile -Value $json -ErrorAction Stop
    }
    catch {
        Write-Host "Couldn't save" -ForegroundColor Red
    }
}

#add favourite function to add favourites (wow)
function Add-Favourite {
    param (
        $story
    )
    $favs = @(Get-Favourites)
    if ($favs.id -contains $story.id) {
        Write-Host "Already Saved" -ForegroundColor Yellow
        return
    }
    $small = [PSCustomObject]@{id = $story.id; title = $story.title; url = $story.url }
    $favs += $small
    Save-Favourites -favs $favs
    Write-Host "Saved" -ForegroundColor Green
}

#open story function to open stories (wow again)
function Open-Story {
    param (
        $chosen
    )
    if ($null -eq $chosen.url ) {
        Start-Process "https://news.ycombinator.com/item?id=$($chosen.id)"
    }
    else {
        Start-Process $chosen.url
            
    }
}

#show favourites to make a list of favourite stories
function Show-Favourites {
    while ($true) {
        $favs = @(Get-Favourites)
        Clear-Host
        Write-Host "Favourites: " -ForegroundColor Green

        if ($favs.count -eq 0) {
            Write-Host "No favourites yet!" -ForegroundColor Yellow
            Read-Host "Press Enter to go back"
            return
        }

        $counter = 1
        foreach ($fav in $favs) {
            Write-Host "$($counter). " -NoNewline -ForegroundColor Cyan
            Write-Host "$($fav.title)"
            $counter++
        }

        $answer = Read-Host "Type a number to open, d to delete or b to go back"

        if ($answer -eq "b") {
            return
        }
        
        #deleting a favourite
        $parts = $answer -split " "

        if ($parts[0] -eq "d") {
            if ($parts.count -lt 2) {
                Write-Host "Type d and a favourite number, like d 2" -ForegroundColor Yellow
                Read-Host "Press enter to continue"
                continue
            }

            try {
                $number = [int]$parts[1]
            }
            catch {
                Write-Host "Type d and a favourite number, like d 2" -ForegroundColor Yellow
                Read-Host "Press enter to continue"
                continue
            }

            if ($number -le $favs.count -and $number -ge 1) {
                $target = $favs[$number - 1]
                $confirm = Read-Host "Remove $($target.title)? (y/n)"
                if ($confirm -eq "y") {
                    $favs = @($favs | Where-Object { $_.id -ne $target.id })
                    Save-Favourites -favs $favs
                }
            }
            else {
                Write-Host "Enter a number within the valid range!" -ForegroundColor Red
                Read-Host "Press enter to continue"
            }
            continue
        }

        try {
            $number = [int]$answer
        }
        catch {
            Write-Host "Type a number, or b to go back" -ForegroundColor Red
            Read-Host "Press Enter to go back"
            continue
        }

        if ($number -ge 1 -and $number -le $favs.Count) {
            Open-Story -chosen $favs[$number - 1]
        }
        else {
            Write-Host "Enter a number within the valid range" -ForegroundColor Red
            Read-Host "Press Enter to go back"
            continue
        }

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
    Write-Host "by $($story.by) with $($story.score) score, $(Get-Age -UnixTime $story.time) " -ForegroundColor DarkGray -NoNewline
    if ($suffix) {
        Write-Host $suffix -ForegroundColor Yellow -NoNewline
        Write-Host ""
    }
    else {
        Write-Host ""
    }
}

#adjusting the headers base on type
$heading = "$((Get-Culture).TextInfo.ToTitleCase($Type)) Stories"

#show all stories function to clear and redraw the stories
function Show-AllStories {
    param (
        $stories, 
        [string]$heading
    )
    Clear-Host
    Write-Host "Hacker News : $($heading)" -ForegroundColor DarkGreen
    #defining counter
    $i = 1
    foreach ($s in $stories) {
        Show-Story -Story $s -Number $i
        $i++
    }

}

#get help command to store all commands in the project
function Show-Help {
    Clear-Host
    Write-Host "Commands" -ForegroundColor Green
    $commands = @(
        [PSCustomObject]@{Key = "<number>"; Does = "Opens a story" }
        [PSCustomObject]@{Key = "f <number>"; Does = "Favourites a story" }
        [PSCustomObject]@{Key = "v"; Does = "View your favourites" }
        [PSCustomObject]@{Key = "d <number>"; Does = "Removes a story from your favourites (in favourites view)" }
        [PSCustomObject]@{Key = "?"; Does = "Shows this screen" }
        [PSCustomObject]@{Key = "q"; Does = "Quits the program" }
        [PSCustomObject]@{Key = "i <number>"; Does = "Shows story details" }
        [PSCustomObject]@{Key = "s <how>"; Does = "Sorts the stories (score, new, default)" }
        [PSCustomObject]@{Key = "stats"; Does = "Shows stats for the list"}
    )
    foreach ($c in $commands) {
        Write-Host ("{0,-12}" -f $c.Key) -NoNewline -ForegroundColor Cyan
        Write-Host $c.Does
    }
    Write-Host ""
    Read-Host "Press Enter to go back"
}

#function for showing details of a story when the user selects it
function Show-Details {
    param(
        $story
    )
    Clear-Host
    Write-Host "Story Details" -ForegroundColor Green
    $rows = @(
        [PSCustomObject]@{Label = "Title"; Value = $story.title }
        [PSCustomObject]@{Label = "Author"; Value = $story.by }
        [PSCustomObject]@{Label = "Score"; Value = $story.score }
        [PSCustomObject]@{Label = "Comments"; Value = ($story.descendants ?? 0) }
        [PSCustomObject]@{Label = "Posted"; Value = "Posted on $([DateTimeOffset]::FromUnixTimeSeconds($story.time).UtcDateTime.ToString("d MMM yyyy HH:mm")), which was $(Get-Age -UnixTime $story.time)" }
        [PSCustomObject]@{Label = "Link"; Value = ($story.url ?? "none (discussion only)") }
        [PSCustomObject]@{Label = "Discussion"; Value = "https://news.ycombinator.com/item?id=$($story.id)" }
    )
    foreach ($r in $rows) {
        Write-Host ("{0,-12}" -f $r.Label) -NoNewline -ForegroundColor Cyan
        Write-Host $r.Value
    }
    Write-Host ""
    Read-Host "Press Enter to go back"
}

#stats function
function Show-Stats {
    param (
        $stories
    )
    Clear-Host
    Write-Host "Statistics" -ForegroundColor Green
    $m = $stories | Measure-Object -Property score -Average -Maximum -Sum
    $top = $stories | Sort-Object -Property score -Descending | Select-Object -First 1
    $commenters = $stories | Measure-Object -Property descendants -Sum
    $topAuthor = $stories | Group-Object -Property by | Sort-Object -Property Count -Descending | Select-Object -First 1
    $noLink = @($($stories) | Where-Object { -not $_.url }).Count


    $rows = @(
        [PSCustomObject]@{Label = "Stories"; Value = $stories.count }
        [PSCustomObject]@{Label = "Avg Score"; Value = [System.Math]::Round($m.average, 1) }
        [PSCustomObject]@{Label = "Top Score"; Value = "$($m.Maximum), $($top.Title)" }
        [PSCustomObject]@{Label = "Comments"; Value = ($commenters.sum ?? 0) }
        [PSCustomObject]@{Label = "Top Author"; Value = "$($topAuthor.name), with $($topAuthor.count) Stories" }
        [PSCustomObject]@{Label = "No Link"; Value = $nolink }
    )

    foreach ($rr in $rows) {
        Write-Host ("{0,-12}" -f $rr.Label) -NoNewline -ForegroundColor Cyan
        Write-Host $rr.Value
    }
    Write-Host ""
    Read-Host "Press enter to go back"
}

#stories array
$stories = @()

#getting the initial 10 stories
#looping to get 10 stories
foreach ($id in $ids[0..($count - 1)]) {
    #getting the story and displaying it
    $s = Get-Story -Id $id
    if ($null -eq $s) {
        continue
    }
    else {
        $stories += $s
    }

}

#setting up the sort functions
$original = $stories

#showing the stories
Show-AllStories -stories $stories -heading $heading

#input validation and breaking
while ($true) {
    # Asking the user for their article of choice
    $answer = (Read-Host "Enter a story number to open (1-$($stories.count)), or ? for help").Trim()
    #input validation and quit option
    if ($answer -eq "q") {
        break
    }

    if ($answer -eq "v") {
        Show-Favourites
        Show-AllStories -stories $stories -heading $heading
        continue
    }

    if ($answer -eq "?") {
        Show-Help
        Show-AllStories -stories $stories -heading $heading
        continue
    }

    if ($answer -eq "stats") {
        Show-Stats -stories $stories
        Show-AllStories -stories $stories -heading $heading
        continue
    }

    $parts = $answer -split " "

    if ($parts[0] -eq "f") {
        if ($parts.count -lt 2) {
            Write-Host "Type f and a story number, like f 3" -ForegroundColor Yellow
            continue
        }
        try {
            $number = [int]$parts[1]
        }
        catch {
            Write-Host "Type f and a story number, like f 3" -ForegroundColor Yellow
            continue
        }

        if ($number -ge 1 -and $number -le $stories.count) {
            Add-Favourite -story $stories[$number - 1]
        }
        else {
            Write-Host "Enter a number within the valid range!"
        }
        continue
    }

    if ($parts[0] -eq "i") {
        if ($parts.count -lt 2) {
            Write-Host "Type i and a story number, like i 3" -ForegroundColor Yellow
            continue
        }
        try {
            $number = [int]$parts[1]
        }
        catch {
            Write-Host "Type i and a story number, like i 3" -ForegroundColor Yellow
            continue
        }
        if ($number -ge 1 -and $number -le $stories.count) {
            
            Show-Details -story $stories[$number - 1]
            Show-AllStories -stories $stories -heading $heading
        }
        else {
            Write-Host "Enter a number within the valid range"
        }
        continue
    }

    if ($parts[0] -eq "s") {
        if ($parts.count -lt 2) {
            Write-Host "Type s score, s new, or s default" -ForegroundColor Yellow
            continue
        }
        $choice = $parts[1]

        if ($choice -eq "score") {
            $stories = @($stories | Sort-Object -property score -Descending)
        }
        elseif ($choice -eq "new") {
            $stories = @($stories | Sort-Object -property time -Descending)
        }
        elseif ($choice -eq "default") {
            $stories = $original
        }
        else {
            Write-Host "Type s score, s new, or s default" -ForegroundColor Yellow
            continue
        }
        Show-AllStories -stories $stories -heading $heading
        continue
    }

    try {
        $storyNum = [int]$answer
    }
    catch {
        Write-Host "Please type a number or q"
        continue
    }

    #Making it open to the correct URL when selected
    if ($storyNum -ge 1 -and $storyNum -le $stories.count) {
        $chosen = $stories[$storyNum - 1]
        Open-Story -Chosen $chosen
        Show-AllStories -stories $stories -heading $heading       
    }
    else {
        Write-Host "Enter a number between 1 - $($stories.count)"
    }

}
