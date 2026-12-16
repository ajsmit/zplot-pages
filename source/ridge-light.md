These lights illustrate bathymetry. The calculation uses a horizontal receiver at each cell and samples directly illuminated slopes above the local horizon in 16 directions. It omits light from below and subsequent reflections. Seafloor detail depends on the underlying survey coverage and interpolation.

Set `engine = "gpu"` on a Mac with a compatible OpenCL device to accelerate the ray calculations. The default uses C++.
