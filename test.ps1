#a file for testing concepts before adding it into my program

<# Test-Feed Function for different types of stories

function Test-Feed {
    param(
    [ValidateSet("top", "new", "best")]
    [string]$Type = "top"
    )
    $endpoints = @{top = "topstories"; new = "newstories"; best = "beststories"}
    "https://hacker-news.firebaseio.com/v0/$($endpoints[$Type]).json"
}

Test-Feed
Test-Feed -Type new
Test-Feed -Type sports
#>