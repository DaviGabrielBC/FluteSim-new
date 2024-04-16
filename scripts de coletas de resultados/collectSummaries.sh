mkdir summaries
for experiment in 2 5 10 20 50 100 200; do
        mkdir summaries/$experiment
        cd $experiment-0
        for folder in $experiment-*; do
                echo $folder
                cp $folder/output/summary.txt ../summaries/$experiment/summary-$folder.txt
        done
        cd ..
done
