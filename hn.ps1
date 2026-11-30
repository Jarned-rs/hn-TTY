# Store the base URL in a variable
$baseURL = "https://hacker-news.firebaseio.com/v0"
$ids = Invoke-RestMethod "https://hacker-news.firebaseio.com/v0/topstories.json"

#looping to get 10 stories
foreach ($l in $ids[0..9]) {
    #Getting the first ID from the list
    $story = Invoke-RestMethod "$baseURL/item/$l.json"
    #getting the title and author
    $story.title
    $story.by
    $story.score
    $l++
}