# Store the base URL in a variable
$link = Invoke-RestMethod "https://hacker-news.firebaseio.com/v0/topstories.json"

#getting the amount of stories and storing them in an array
$link.count
$link[0..4]

#Getting the first ID from the list
$story = Invoke-RestMethod "https://hacker-news.firebaseio.com/v0/item/$($link[0]).json"

#fetching it
$story | Get-Member

#getting the title and author
$story.title
$story.by
$story.score

#making it a string
"$(story.score) points by $(story.by)"