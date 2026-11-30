#!/bin/bash
#This bash script uses a txt file and keywords as inputs.
#It reads through the txt file line by line, building paragraphs.
#Then it reads through each paragraph and if it detects a keyword, it saves the paragraph.
#Once all the paragraphs are saved, it sends them all to a gemini API, which returns an HTML file that displays the summarized text as well as a prediction of the future markets.

#Reqs: THE_ARTICLE.txt, keyword1, keyword2...
#Prior needs: GEMINI_API_KEY="INPUT_YOUR_KEY_HERE", jq installed
#jq is used for the formatting text for the API, on both the sending and receiving ends.

#				 part 1, check txt file and keyword inputs.
# If there are less than 2 inputs, then the terminal will print how to properly input the articles and keywords
# Saves the first input as the article and the rest as the keywords.
if [ $# -lt 2 ]; then
	echo "Usage guide: $0 article.txt keyword1 keyword2 ... keywordN"
	exit 1
fi

article="$1"
shift
keywords=("$@")

# 				part 2 Saved Paragraph File
# This part saves the matched paragraphs into matches.txt, which is then sent to the Gemini API

#Deletes prev file and creates a fresh copy
rm -f matches.txt
touch matches.txt

# Create method called check_paragraph, which checks a singular paragraph for the given keywords.
# It is not case sensitive. 
# For each keyword(kw), in the list of keywords, if para contains kw, saves para into matches.txt
# Automatically returns so that there are no duplicates.
check_paragraph() {
  for kw in "${keywords[@]}"; do
    if echo "$1" | grep -qiw "$kw"; then
      echo "Found \"$kw\":$1"
      echo "$1" >> matches.txt
      echo "" >> matches.txt
      return
    fi
  done
}


#				part 3 Reading and splitting the article
# This part read the article and splits it into paragraphs based off of empty lines
# This is done by adding lines together until there is a blank line, which then stops the paragraph and moves on to the next
# For each paragraph, we call check_paragraph, to check for keywords.

#paragrah var to store paragraph
paragraph=""

#Runs while there is a next line or if it is the last line
while read -r line || [ -n "$line" ]; do
  if [ "$line" = "" ]; then
    # blank line found, para ends.
    if [ "$paragraph" != "" ]; then
      check_paragraph "$paragraph"
	#If the paragraph var holds a paragraph, it runs check_paragraph on paragraph var
    fi
    paragraph=""
	#Clears the paragraph variable for the next iteration
  else
    paragraph="$paragraph $line"
	#adds next line to paragraph if the paragraph is still going
  fi
done < "$article"
#Feeds the next line

if [ "$paragraph" != "" ]; then
  check_paragraph "$paragraph"
fi
#Checks the last paragraph, as there is no blank line after the last paragraph.




#				part 4 no keyword matches

#If matches.txt is empty and exists
if [ ! -s matches.txt ]; then
  echo "(${keywords[*]}) were not found within $article"
  exit 1
fi



#				part 5 prompt for the ai model

# ---------- Step 5: write the prompt ----------
cat > prompt.txt <<EOF
based off of these paragraphs from articles containing these specific keywords: ${keywords[*]}.
Write a webpage using HTML and javascript, that is both professional and sleek, that:
1. Summarizes the keypoints from the paragraphs sent, without being redundant.
2. Generates a prediction on the future of a company's stock, giving a line of reasoning as to why the stock will move the way it will move
3. Give a quick summary as to why the stock would be a good or bad investment
4. Add a reminder that this is AI based and not financial advice.
5. Make every HTML file in the same style so that there is no variance between articles for the html file
Reply with only the HTML code for the webpage

EOF

cat matches.txt >> prompt.txt

# 				part 6 convert the prompt into JSON so its compatible wih API
# For the API, I will be using the gemini-3.5-flash
jq -Rs '{contents: [{parts: [{text: .}]}]}' prompt.txt > request.json


#				part 7 send the converted request into the API

echo "Sending paragraphs"
curl -s "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash:generateContent" \
  -H "x-goog-api-key: $GEMINI_API_KEY" \
  -H "Content-Type: application/json" \
  -X POST \
  -d @request.json > response.json


#				part 8 check for errors with API before saving
#If there is the kewyrod "error" in the output msg, then returns error
if grep -q '"error"' response.json; then
  echo "The API resulted in an error"
  jq -r '.error.message' response.json
  exit 1
fi

jq -r '.candidates[0].content.parts[0].text' response.json | sed '/^```/d' > report.html

echo "Open the reports.html to see the results"



#				part 9 open the file via localhost"
echo "The code is fully finished. Opening http://localhost:8000/report.html"
echo "Press Ctrl+C to stop the server."

(sleep 1; open "http://localhost:8000/report.html") &
python3 -m http.server 8000 --bind 127.0.0.1
