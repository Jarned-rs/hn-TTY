# hn-TTY

hn-TTY is a basic news reader writen in powershell. It allows you to open stories, favourite stories, sort and see stats based on the stories displayed. It uses the Hacker news API to get stories and the rest is done in this script.

# Why I made it?
I made the project as a good introduction into the basics of powershell (variables, loops, functions) and it's my first project where I'm using an API. Hacker news was my API of choice as it's a free API, no login and the commands where simple to use in the script.

# Features
- 3 Type modes to choose what stories you want to see (new, best, top)
- A clear UI to allow for easy use
- Open in browser functionality
- Favourites that save between use 
- Story Details
- Sorting
- Statistics for the stories shown
- Help screen

# Requirements
- Powershell 7 or later (the script uses "??" which is only found in powershell 7 or later)
- An internet connenction and browser
- Windows has been tested (not sure about other OS's!)
- This execution policy "Set-ExecutionPolicy RemoteSigned -Scope CurrentUser"

# Install & Run
Run this command:
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/Jarned-rs/hn-TTY/main/hn.ps1" -OutFile hn.ps1

or
curl.exe -L -o hn.ps1 https://raw.githubusercontent.com/Jarned-rs/hn-TTY/main/hn.ps1

Then use this to run it:
.\hn.ps1

# How to use
If you are using the program for the first time, read this before using:
- When starting the program, assign the parameteres when starting to control how many stories should appear and the type E.G ".\hn.ps1 -Count 6 -Type best
- When it loads, I would suggest using "?" to see the help screen and fully utilise the program
- Favourites are stored in favourites.json

# Photos
![Screenshot1]("C:\Users\andre\Downloads\Screenshot 2026-12-05 143456.png")
![Screenshot2]("C:\Users\andre\Downloads\Screenshot 2026-12-05 143357.png")
![Screenshot3]("c:\Users\andre\Downloads\Screenshot 2026-12-05 143343.png")

