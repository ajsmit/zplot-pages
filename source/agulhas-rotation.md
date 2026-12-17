## A flow with a known solution

The ocean examples use surface currents. Here we prescribe a three-dimensional velocity at each grid point so that we can check the particle positions independently.

In A the fluid rotates at one radian per second. In B the angular velocity falls linearly to zero over ten seconds. Integrating the angular velocity gives ten radians in A and five in B. All seven particles rise from 5 m to 75 m and remain 33 m from the axis. The cylinders mark two radii.

The script checks every final position in all three coordinates to within 0.00001 m. Try increasing the integration step and reducing the number of steps to keep the duration fixed. Examine how the final positions change with step size.
