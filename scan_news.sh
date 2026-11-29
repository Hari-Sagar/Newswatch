#!/bin/bash
#This bash script uses a txt file and keywords as inputs.
#It reads through the txt file line by line, building paragraphs.
#Then it reads through each paragraph and if it detects a keyword, it saves the paragraph.
#Once all the paragraphs are saved, it sends them all to a chatgpt API, which returns an HTML file that displays the summarized text as well as a prediction of the future markets.

#Reqs: THE_ARTICLE.txt, keyword1, keyword2...
#Prior needs: OPENAI_API_KEY="sk-...", jq installed
#jq is used for the formatting text for the API, on both the sending and receiving ends.


