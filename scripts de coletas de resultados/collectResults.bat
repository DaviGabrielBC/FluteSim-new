cd SimulationResults
for %%x in (2 5 10 20 50 100) do (
   echo %%x
   cd %%x
   copy elapsedTime-*.txt totalElapsedTime.txt
   copy numberOfSuccessfulDrones-*.txt totalNumberOfSuccessfulDrones.txt
   for /l %%t in (0, 1, 29) do (
   echo %%x-%%t
   copy totalTravelTime-%%t-*.txt totalTotalTravelTime-%%t.txt
   copy collisionDistanceToTheBase-%%t-*.txt totalCollisionDistanceToTheBase-%%t.txt
   copy timeUntilCollision-%%t-*.txt totalTimeUntilCollision-%%t.txt
   copy maximumDistance-%%t-*.txt totalMaximumDistance-%%t.txt
   copy collisionPosition-%%t-*.txt totalCollisionPosition-%%t.txt
   copy takeoffTime-%%t-*.txt totalTakeoffTime-%%t.txt
   copy travelledDistance-%%t-*.txt totalTravelledDistance-%%t.txt
   copy cruiseTime-%%t-*.txt totalCruiseTime-%%t.txt
   copy deliveryTime-%%t-*.txt totalDeliveryTime-%%t.txt
   copy landingTime-%%t-*.txt totalLandingTime-%%t.txt
   )
   copy totalTotalTravelTime-%%t.txt totalTotalTotalTravelTime.txt
   copy totalCollisionDistanceToTheBase-%%t.txt totalTotalCollisionDistanceToTheBase.txt
   copy totalTimeUntilCollision-%%t.txt totalTotalTimeUntilCollision.txt
   copy totalMaximumDistance-%%t.txt totalTotalMaximumDistance.txt
   copy totalCollisionPosition-%%t.txt totalTotalCollisionPosition.txt
   copy totalTakeoffTime-%%t.txt totalTotalTakeoffTime.txt
   copy totalTravelledDistance-%%t.txt totalTotalTravelledDistance.txt
   copy totalCruiseTime-%%t.txt totalTotalCruiseTime.txt
   copy totalDeliveryTime-%%t.txt totalTotalDeliveryTime.txt
   copy totalLandingTime-%%t.txt totalTotalLandingTime.txt
   cd ..
)
cd ..