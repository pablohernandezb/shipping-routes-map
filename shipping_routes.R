#### 1. Libraries ####

pacman::p_load(
  tidyverse, terra,
  sf, giscoR, ggnewscale
)

#### 2. Download, and load traffic data ####

url <- "https://datacatalogfiles.worldbank.org/ddh-published/0037580/5/DR0045406/shipdensity_global.zip"
destfile <- basename(url)

option(timeout = 999)

download.file(
  url = url,
  destfile = destfile,
  mode = "wb"
)

source("decompress_file.R")

decompress_file(
  directory = getwd(),
  file = destfile
)

rastfile <- gsub(
  ".zip",
  ".tif",
  destfile
)

global_traffic <- terra::rast(rastfile)

#### 3. Select the area of interest ####

# Find bbox on http://bboxfinder.com/

# -74.223633,5.003394,-57.875977,17.518344

xmin <- -74.223633
ymin <- 5.003394
xmax <- -57.875977
ymax <- 17.518344

bounding_box <- sf::st_sfc(
  sf::st_polygon(
    list(
      cbind(
        c(xmin, xmax, xmax, xmin, xmin),
        c(ymin, ymin, ymax, ymax, ymin)
      )
    )
  ), crs = 4326
)

shipping_traffic <- terra::crop(
  x = global_traffic,
  y = bounding_box,
  snap = "in"
)

terra::plot(shipping_traffic_clean)

shipping_traffic_clean <- terra::ifel(
  shipping_traffic == 0,
  NA,
  shipping_traffic
)

#### 4. Get continent layer data ####

# Download the Global Administrative Boundary data (level 0 is the countries)
# GiscoR is excellent for getting simple boundary data quickly.
continent_sf <- giscoR::gisco_get_countries(
  resolution = "3", # 1:60M, 3:20M, 10:3M resolution (higher is more detailed)
  # The coordinate reference system (CRS) of 4326 is WGS84, matching your input
  epsg = "4326"
) |>
  # Crop the country data to your bounding box for efficiency and plotting
  sf::st_intersection(bounding_box)

#### 5. Map ####

# Blues - Commercial
# Greens - Fishing
# Reds 3 - Oil and Gas
# Oranges - Leisure
# purples - Passenger

shipping_traffic_cols <- hcl.colors(
  n = 5,
  palette = "Blues 3"
)

scales::show_col(
  shipping_traffic_cols,
  ncol = 5,
  labels = TRUE
)

shipping_traffic_pal <- colorRampPalette(
  shipping_traffic_cols[1:4],
)(256)

shipping_traffic_df <- as.data.frame(
  shipping_traffic_clean,
  xy = TRUE,
  na.rm = TRUE
)

head(shipping_traffic_df)

h <- nrow(shipping_traffic_clean)
w <- ncol(shipping_traffic_clean)

map <- ggplot() +
  geom_raster(
    data = shipping_traffic_df,
    aes(
      x = x,
      y = y,
      fill = shipdensity_global
    )
  ) +
  scale_fill_gradientn(
    colors = shipping_traffic_pal
  ) +
  theme_void() +
  theme(
    legend.position = "none",
    plot.margin = unit(
      c(
        t = -1, r = -1,
        b = -1, l = -1
      ), "cm"
    ),
    # New elements to set the background to black
    plot.background = element_rect(fill = "black", color = NA),
    panel.background = element_rect(fill = "black", color = NA),
    legend.background = element_rect(fill = "black", color = NA)
  )


ggsave(
  filename = "shipping_traffic_density_CARIBBEAN.png",
  plot = map,
  width = w/100,
  height = h/100
)