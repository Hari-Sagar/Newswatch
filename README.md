# Newswatch

This project is a bash script that reads through given stock market news articles for big tech keywords in order to create a prediction for upcoming stock movements
## The Problem

As big tech expands, it is difficult for the average person to keep up with technology. There are new models and new technology being published every day, and it leaves the average person behind in a field that requires a lot of knowledge. 

The project reads from 1 article and can take as many keywords as wanted. However, more keywords result in a longer running time.
## How It Works

Read the article: the script reads a .txt file line by line and groups the lines into paragraphs, using blank lines as the separator.
Find keywords: each paragraph is checked for your keywords(not case sensitive). the paragraphs are then saved.
Build the prompt: your instructions and all the matching paragraphs are se t to prompt.txt. 
Call Gemini: jq converts the prompt into JSON form and curl sends it to the Gemini API. The reply is saved to response.json.
Make the page: the HTML is pulled out from gemini and saved as report.html.
Open it: a local Python web server opens the page at http://localhost:8000/report.html.


<img width="673" height="1662" alt="Flowchart drawio" src="https://github.com/user-attachments/assets/faea0562-44f6-452d-b29c-b486c373ba9b" />


## Tech Stack

- **Language:** Bash, Python
- **Libraries:** jq
- **External tools:** curl, grep, cron

## Setup

### 1. Clone the repository
```bash
git clone https://github.com/Hari-Sagar/Newswatch.git
cd Newswatch
```

### 2. Install jq
macOS (with [Homebrew](https://brew.sh)):
```bash
brew install jq
```

### 3. Get a Gemini API key
1. Go to [Google AI Studio](https://aistudio.google.com).
2. After signing in, go to dashboard
3. Click **Get API key**, then **Create API key**.
4. Copy the key and don't share it.

### 4. Save the key in your terminal

```bash
export GEMINI_API_KEY="your-key-here"
```

Check it worked (prints only the first 6 characters):
```bash
echo ${GEMINI_API_KEY:0:6}
```

### 5. Make the script runnable
```bash
chmod +x scan_news.sh
```

---

## Usage

### 1. Get an article as a text file
Copy the article text from your browser or use a website to txt converter and paste it into a new file:
Txt converter that I used: Firecrawl (https://www.firecrawl.dev/tools/website-to-text)
```bash
nano article.txt
```
Paste, then save with **Ctrl+O**, **Enter**, and exit with **Ctrl+X**. Keep the blank lines between paragraphs, since that is how the script tells paragraphs apart.

### 2. Run the script
```bash
./scan_news.sh article.txt keyword1 keyword2 ...
```
Example:
```bash
./scan_news.sh article.txt nvidia apple
```

You will see each matching paragraph as it is found, then `Sending paragraphs`. After Gemini replies, your browser opens the report. Gemini usually takes 1-2 minutes.

### 3. Stop the server
When you're done looking at the report, press **Ctrl+C** in the terminal to end the connection.

### Quick test
To check everything works before using a real article, create `test.txt` and copy the paragraphs below into it.
```
Nvidia shares jumped 4% after strong earnings guidance.
Analysts expect demand for AI chips to keep growing.

The weather in Chicago was cold and windy today.

Apple announced a new chip, but iPhone sales slowed
in China this quarter.
```
Then run:
```bash
./scan_news.sh test.txt nvidia apple
```
It should find the Nvidia and Apple paragraphs and skip the weather paragraph.


## Roadmap
- [ yes ] Work with multiple companies
- [ yes ] Improve ui of the html file
- [ x ] Notifications when found description
- [ x ] Track accuracy each day based on previous testing iterations
- [ x ] auto update companies based off of performance and relevancy.

## Author

Hari Sagar, https://github.com/Hari-Sagar.
