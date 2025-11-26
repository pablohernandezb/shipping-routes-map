# Visualizing Shipping Traffic Density in Venezuelan Ports

This project creates detailed visualizations of maritime shipping traffic density across different vessel types in the Caribbean region, with a focus on Venezuelan ports.

## Overview

The project analyzes and visualizes global shipping traffic data from the World Bank, filtered to the Caribbean region around Venezuela. It displays five distinct shipping traffic categories:

- **Commercial** - General commercial shipping (Blue)
- **Fishing** - Fishing vessel traffic (Green)
- **Leisure** - Recreational vessels (Red)
- **Oil & Gas** - Petroleum industry vessels (Orange)
- **Passenger** - Cruise and passenger ships (Purple)

## Data Sources

- **Shipping Traffic Data**: [World Bank Data Catalog - Ship Density](https://datacatalogfiles.worldbank.org/ddh-published/0037580/5/DR0045406/shipdensity_global.zip)
- **Port Locations**: `Puertos.geojson` - Venezuelan port coordinates and metadata

## Project Structure

```
├── shipping_routes.R           # Main script for overall traffic visualization
├── shipping_routes_types.R     # Script for traffic visualization by vessel type
├── decompress_file.R           # Utility function for decompressing downloaded files
├── Puertos.geojson             # GeoJSON file with Venezuelan port locations
├── screenshots/                # Output directory for generated maps
└── ShipDensity_*/              # Organized traffic data by vessel type
    ├── ShipDensity_Commercial/
    ├── ShipDensity_Fishing/
    ├── ShipDensity_Leisure/
    ├── ShipDensity_OilGas/
    └── ShipDensity_Passenger/
```

## Requirements

### R Packages

```r
tidyverse     # Data manipulation and visualization
terra         # Raster data handling
sf            # Spatial data handling
giscoR        # Geographic boundary data
ggnewscale    # Multiple fill scales in ggplot2
```

Install all dependencies:
```r
pacman::p_load(tidyverse, terra, sf, giscoR, ggnewscale)
```

## Usage

### Generate Overall Traffic Map

Run [shipping_routes.R](shipping_routes.R) to create a single visualization of all shipping traffic combined:

```r
source("shipping_routes.R")
```

Output: `shipping_traffic_density_CARIBBEAN.png`

### Generate Traffic by Vessel Type

Run [shipping_routes_types.R](shipping_routes_types.R) to create individual maps for each vessel type and a combined visualization with all five layers:

```r
source("shipping_routes_types.R")
```

Output: `shipping_traffic_bytype_CARIBBEAN_with_ports.png`

## Key Features

- **Bounding Box**: The Caribbean region is defined by coordinates:
  - West: -74.22°, East: -57.88°
  - South: 5.00°, North: 17.52°

- **Port Labels**: 18 major Venezuelan ports are labeled with custom positioning to avoid overlap
- **Black Background**: Maps use a black background for high contrast visualization
- **Color-Coded Traffic**: Each vessel type uses a distinct color palette for easy differentiation

## How It Works

1. **Data Download**: Automatically downloads the World Bank shipping density dataset
2. **Data Extraction**: Decompresses the ZIP file containing raster data for each traffic type
3. **Spatial Cropping**: Extracts the Caribbean region from global datasets
4. **Data Cleaning**: Removes zero values (no traffic) for clearer visualization
5. **Port Overlay**: Adds Venezuelan port locations from GeoJSON file
6. **Visualization**: Creates publication-quality maps using ggplot2

## File Descriptions

- [shipping_routes.R](shipping_routes.R) - Overall traffic visualization
- [shipping_routes_types.R](shipping_routes_types.R) - Traffic by vessel type with separate and combined maps
- [decompress_file.R](decompress_file.R) - Helper function for unzipping downloaded data
- [Puertos.geojson](Puertos.geojson) - Port locations and metadata

## Output

Maps are saved as high-resolution PNG files in the project directory and can also be stored in the `screenshots/` folder.

## Notes

- The initial download may take several minutes due to file size
- Ensure sufficient disk space for raster data (~500MB+ when decompressed)
- Port label positions are manually tuned to handle overlapping locations
- The timeout setting is increased to accommodate the large dataset

## License

Data sourced from the World Bank Data Catalog.