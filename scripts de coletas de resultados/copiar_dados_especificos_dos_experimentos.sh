#for dadfolder in DoNothing_poisson12 SeoKimKimTsourdos_poisson13 SingleDrone_poisson12 MultiDrone_poisson12 SpeedDrone_poisson12; do
for dadfolder in SingleDrone_poisson12 MultiDrone_poisson12 SpeedDrone_poisson12; do
	cd $dadfolder
	pwd
	cd SimulationResults
	for folder in 2000-0 2000-1 2000-2 2000-3; do
		cd $folder
		mkdir lucas-$folder
		cp collisionTripStep-* lucas-$folder/
		cp collisionPosition-* lucas-$folder/
		cp whichPairOfDronesCollidedForReal-* lucas-$folder/
		cd ..
	done

	for folder in 2000-0 2000-1 2000-2 2000-3; do
		cd $folder
		mkdir lucas-$folder
		mv lucas-$folder ../
		cd ..
	done
	cd ../..
done
