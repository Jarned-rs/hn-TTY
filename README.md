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
```Powershell
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/Jarned-rs/hn-TTY/main/hn.ps1" -OutFile hn.ps1
```
or
```Powershell
curl.exe -L -o hn.ps1 https://raw.githubusercontent.com/Jarned-rs/hn-TTY/main/hn.ps1
```

Then use this to run it:
.\hn.ps1 or .\hn.ps1 -Count 6 -Type best (to set how many stories and what type to see)

# How to use
If you are using the program for the first time, read this before using:
- When starting the program, assign the parameteres when starting to control how many stories should appear and the type 
- When it loads, I would suggest using "?" to see the help screen and fully utilise the program
- Favourites are stored in favourites.json

# Photos
<img width="623" height="227" alt="Screenshot 2026-12-05 143456" src="https://github.com/user-attachments/assets/813dc426-fdb1-4c94-ad20-d75e16d1fe14" />
<img width="965" height="138" alt="Screenshot 2026-12-05 143343" src="https://github.com/user-attachments/assets/c82e52c9-c746-4408-b5ea-db14272cd3b5" />
<img width="538" height="92" alt="Screenshot 2026-12-05 143357" src="https://github.com/user-attachments/assets/949c1a32-3332-4187-b26b-6dd40f5681a7" />


