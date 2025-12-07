#! /usr/bin/env bash

# Given one input file of audio or video, this creates a series of files splitting the original, according to a list with timestamps.
# «tracks.conf» is the a simple text file with each track per line in the format of
# TRACKNAME=START_TIME
# Where START_TIME is the number of seconds into the original file to split from.
# Output is saved to a «split_tracks» folder at the given directory.
#TODO: The split tracks are still getting the time codes of the original file!


no_err=true

# A set of defaults:
path_to="/home/theklo/Desktop/music_anthology"
in_file="A_Song.flac"
tracks="tracks.conf"

# Use Arguments instead of hard-coded input.
read -i "$path_to" -p $'Original File Folder:\t' -e path_to
read -i "$in_file" -p $'Original File Name:\t' -e in_file
read -i "$tracks" -p $'Track List File:\t' -e tracks

echo " "  # Just for the newline

if  $no_err; then

	# Build the intel about the file
	suffix="${in_file##*.}"  # Get the original filename extension
	label=()  # List of song titles
	incision=()  # List of timestamps where the track starts (INDEX01 in .cue files)
	amount=0  # Count of how many tracks are referred

	old_ifs=IFS
	IFS="="
	while read -r title stamp; do
		label+=($title)
		incision+=($stamp)
		((amount++))
	done < "$path_to/$tracks"
	((amount--))
	
	mkdir "$path_to/split_tracks/" # Create landing folder
	echo " "  # Leave a newline here

	# Find the ending of the original file
	incision+=($( \
	ffprobe -i "$path_to/$in_file" \
	-show_entries format=duration \
	-sexagesimal \
	-v quiet \
	-of csv="p=0" \
	| rev | cut -c 8- | rev \
	))

	# Do the thing
	for idx in $(seq -s "=" 0 $amount); do
		echo "Track $idx:			${label[$idx]}"
		ffmpeg -ss ${incision[$idx]} \
		-to ${incision[$(($idx+1))]} \
		-i "$path_to/$in_file" \
		-map 0 \
		-codec copy \
		-loglevel fatal \
		-metadata title=${label[$idx]} \
		-metadata track=$(($idx+1)) \
		"$path_to/split_tracks/${label[$idx]}.$suffix"
	done

	IFS=$old_ifs
	echo " "
	echo "Job Finished"
else
	echo "Job wasn't performed"

fi

# Leave terminal open after executing
# exec $SHELL
read -t 255 -p $'Press Enter key to quit.\n'
