cd SimulationResults
for folder in 2000-0 2000-1 2000-2 2000-3; do
        cd $folder
	find . -type f -iname "whichPairOfDronesCollided-*.txt" -exec sed -i 's/drone //g' {} +
	find . -type f -iname "whichDronesCollided-*.txt" -exec sed -i 's/drone //g' {} +
	find . -type f -iname "totalDetectedDronesAtCollision-*.txt" -exec sed -i 's/drone //g' {} +
	find . -type f -iname "collisionPosition-*.txt" -exec sed -i 's/( //g' {} +
	find . -type f -iname "collisionPosition-*.txt" -exec sed -i 's/) //g' {} +
	find . -type f -iname "totalDetectedDronesAtCollision-*.txt" -exec sed -i 's/ /\n/g' {} +
	find . -type f -iname "totalDetectedDronesAtCollision-*.txt" | while read FILE; do sort --unique "${FILE}" --output="${FILE}" ; done
	find . -type f -iname "numberOfDeviations-*.txt" -exec sed -i '1s/^/to,ta,ou,de,re,la,me\n/' {} \;
	find . -type f -iname "numberOfDeviations-*.txt" | while read FILE; do uniq "${FILE}" > "${FILE}" ; done
	#for exec in {0..29}; do
	#find . -type f -iname "numberOfDeviations-0-drone*.txt" -exec cat -i > numberOfDeviations-0.txt +
	#done
	#for secondFolder in 2000-0 2000-1 2000-2 2000-3 2000-4 2000-5 2000-6 2000-7 2000-8 2000-9 2000-10 2000-11 2000-12 2000-13 2000-14 2000-15 2000-16 2000-17 2000-18 2000-19 2000-20 2000-21 2000-22 2000-23 2000-24 2000-25 2000-26 2000-27 2000-28 2000-29; do
	#	cd $secondFolder/output
	#	ls -la | grep -e "^-" | wc -l
	#	cd ..
	#done
	cd ..
done

echo "numberOfSuccessfulDrones[30,1],elapsedTime[30,1],collisionDistanceToTheBase[vary,30],takeoffTime[100,30],outwardJourneyTime[100,30],deliveryLandingTime[100,30],deliveryTakeoffTime[100,30],returnTripTime[100,30],landingTime[100,30],totalTravelTime[100,30],timeUntilCollision[vary,30],maximumDistance[30,1],travelledDistance[30,1],collisionTripStep[30,1],whichPairOfDronesCollided[vary,2*30], collidedAfterDeviationAndHowManyDeviations[vary,2*30],collidedDroneWasTheFirstDetectedDrone[30,1],maxLengthExecutionTDDAC[30,1], whichDronesCollided[vary,vary2*30],totalDetectedDronesAtCollision[vary,vary2*30]" > header.csv
