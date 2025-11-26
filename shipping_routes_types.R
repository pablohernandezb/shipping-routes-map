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

global_traffic_commercial <- terra::rast("ShipDensity_Commercial/ShipDensity_Commercial1.tif")
global_traffic_fishing <- terra::rast("ShipDensity_Fishing/ShipDensity_Fishing1.tif")
global_traffic_leisure <- terra::rast("ShipDensity_Leisure/ShipDensity_Leisure1.tif")
global_traffic_oilgas <- terra::rast("ShipDensity_OilGas/ShipDensity_OilGas1.tif")
global_traffic_passenger <- terra::rast("ShipDensity_Passenger/ShipDensity_Passenger1.tif")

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

shipping_traffic_commercial <- terra::crop(
  x = global_traffic_commercial,
  y = bounding_box,
  snap = "in"
)

shipping_traffic_fishing <- terra::crop(
  x = global_traffic_fishing,
  y = bounding_box,
  snap = "in"
)

shipping_traffic_leisure <- terra::crop(
  x = global_traffic_leisure,
  y = bounding_box,
  snap = "in"
)

shipping_traffic_oilgas <- terra::crop(
  x = global_traffic_oilgas,
  y = bounding_box,
  snap = "in"
)

shipping_traffic_passenger <- terra::crop(
  x = global_traffic_passenger,
  y = bounding_box,
  snap = "in"
)

shipping_traffic_commercial_clean <- terra::ifel(
  shipping_traffic_commercial == 0,
  NA,
  shipping_traffic_commercial
)

terra::plot(shipping_traffic_commercial_clean)

shipping_traffic_fishing_clean <- terra::ifel(
  shipping_traffic_fishing == 0,
  NA,
  shipping_traffic_fishing
)

terra::plot(shipping_traffic_fishing_clean)

shipping_traffic_leisure_clean <- terra::ifel(
  shipping_traffic_leisure == 0,
  NA,
  shipping_traffic_leisure
)

terra::plot(shipping_traffic_leisure_clean)

shipping_traffic_oilgas_clean <- terra::ifel(
  shipping_traffic_oilgas == 0,
  NA,
  shipping_traffic_oilgas
)

terra::plot(shipping_traffic_oilgas_clean)

shipping_traffic_passenger_clean <- terra::ifel(
  shipping_traffic_passenger == 0,
  NA,
  shipping_traffic_passenger
)

terra::plot(shipping_traffic_passenger_clean)


#### 4. Get ports data ####

ports_file <- "Puertos.geojson"

ports <- st_read(ports_file)

ports <- ports[c(1:15,17,18),]

# Rename Puerto Comercial Eulalia Buroz
ports <- ports %>%
  mutate(
    nomcenpob = if_else(
      nomcenpob == "Puerto Comercial Eulalia Buroz",
      "Puerto Eulalia Buroz",
      nomcenpob
    )
  )

# Create custom nudge values for overlapping ports
ports <- ports %>%
  mutate(
    nudge_x_custom = case_when(
      nomcenpob == "Puerto Cruz" ~ 0.4,
      nomcenpob == "Puerto Maya" ~ -0.35,
      nomcenpob == "Puerto de Guanta" ~ 0.65,
      nomcenpob == "Puerto La Cruz" ~ 0.5,
      nomcenpob == "Puerto Maya" ~ -2.5,
      nomcenpob == "Puerto Eulalia Buroz" ~ -0.75,
      nomcenpob == "Puerto de Maracaibo" ~ 0.75,
      nomcenpob == "Puerto Cabello" ~ -0.5,
      nomcenpob == "Puerto La Guaira" ~ 0.6,
      nomcenpob == "Puerto Guamache" ~ 0,
      TRUE ~ 0
    ),
    nudge_y_custom = case_when(
      nomcenpob == "Puerto Cruz" ~ -0.15,
      nomcenpob == "Puerto Maya" ~ 0.15,
      nomcenpob == "Puerto de Guanta" ~ 0,
      nomcenpob == "Puerto La Cruz" ~ -0.1,
      nomcenpob == "Puerto Maya" ~ -0.1,
      nomcenpob == "Puerto Eulalia Buroz" ~ 0.1,
      nomcenpob == "Puerto de Maracaibo" ~ -0.1,
      nomcenpob == "Puerto Cabello" ~ -0.1,
      nomcenpob == "Puerto La Guaira" ~ -0.05,
      nomcenpob == "Puerto Guamache" ~ 0.15,
      nomcenpob == "Puerto Unare" ~ -0.15,
      TRUE ~ -0.175
    )
  )

#### 5. Map ####

# Blues - Commercial
# Greens - Fishing
# Reds 3 - Oil and Gas
# Oranges - Leisure
# purples - Passenger

# Commercial
shipping_traffic_commercial_cols <- hcl.colors(
  n = 5,
  palette = "Blues 3"
)

scales::show_col(
  shipping_traffic_commercial_cols,
  ncol = 5,
  labels = TRUE
)

shipping_traffic_commercial_pal <- colorRampPalette(
  shipping_traffic_commercial_cols[1:4],
)(256)

shipping_traffic_commercial_df <- as.data.frame(
  shipping_traffic_commercial_clean,
  xy = TRUE,
  na.rm = TRUE
)

  # Fishing
  shipping_traffic_fishing_cols <- hcl.colors(
    n = 5,
    palette = "Greens"
  )

scales::show_col(
  shipping_traffic_fishing_cols,
  ncol = 5,
  labels = TRUE
)

shipping_traffic_fishing_pal <- colorRampPalette(
  shipping_traffic_fishing_cols[1:4],
)(256)

shipping_traffic_fishing_df <- as.data.frame(
  shipping_traffic_fishing_clean,
  xy = TRUE,
  na.rm = TRUE
)


  # Leisure
  shipping_traffic_leisure_cols <- hcl.colors(
    n = 5,
    palette = "Reds 3"
  )

scales::show_col(
  shipping_traffic_leisure_cols,
  ncol = 5,
  labels = TRUE
)

shipping_traffic_leisure_pal <- colorRampPalette(
  shipping_traffic_leisure_cols[1:4],
)(256)

shipping_traffic_leisure_df <- as.data.frame(
  shipping_traffic_leisure_clean,
  xy = TRUE,
  na.rm = TRUE
)


  # Oil & Gas
  shipping_traffic_oilgas_cols <- hcl.colors(
    n = 5,
    palette = "Oranges"
  )

scales::show_col(
  shipping_traffic_oilgas_cols,
  ncol = 5,
  labels = TRUE
)

shipping_traffic_oilgas_pal <- colorRampPalette(
  shipping_traffic_oilgas_cols[1:4],
)(256)

shipping_traffic_oilgas_df <- as.data.frame(
  shipping_traffic_oilgas_clean,
  xy = TRUE,
  na.rm = TRUE
)


  # Passenger
  shipping_traffic_passenger_cols <- hcl.colors(
    n = 5,
    palette = "Purples"
  )

scales::show_col(
  shipping_traffic_passenger_cols,
  ncol = 5,
  labels = TRUE
)

shipping_traffic_passenger_pal <- colorRampPalette(
  shipping_traffic_passenger_cols[1:4],
)(256)

shipping_traffic_passenger_df <- as.data.frame(
  shipping_traffic_passenger_clean,
  xy = TRUE,
  na.rm = TRUE
)

#### 6. Separated maps with ports ####

# Commercial Map
map_commercial <- ggplot() +
  geom_raster(
    data = shipping_traffic_commercial_df,
    aes(
      x = x,
      y = y,
      fill = shipdensity_global
    )
  ) +
  scale_fill_gradientn(
    colors = shipping_traffic_commercial_pal
  ) +
  geom_sf(
    data = ports,
    color = "white",
    size = 2
  ) +
  geom_sf_text(
    data = ports,
    aes(label = nomcenpob),
    color = "white",
    size = 3,
    nudge_x = ports$nudge_x_custom,
    nudge_y = ports$nudge_y_custom,
    check_overlap = TRUE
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
    plot.background = element_rect(fill = "black", color = NA),
    panel.background = element_rect(fill = "black", color = NA),
    legend.background = element_rect(fill = "black", color = NA)
  )


# Fishing Map
map_fishing <- ggplot() +
  geom_raster(
    data = shipping_traffic_fishing_df,
    aes(
      x = x,
      y = y,
      fill = shipdensity_global
    )
  ) +
  scale_fill_gradientn(
    colors = shipping_traffic_fishing_pal
  ) +
  geom_sf(
    data = ports,
    color = "white",
    size = 2
  ) +
  geom_sf_text(
    data = ports,
    aes(label = nomcenpob),
    color = "white",
    size = 3,
    nudge_x = ports$nudge_x_custom,
    nudge_y = ports$nudge_y_custom,
    check_overlap = TRUE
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
    plot.background = element_rect(fill = "black", color = NA),
    panel.background = element_rect(fill = "black", color = NA),
    legend.background = element_rect(fill = "black", color = NA)
  )


# Leisure Map
map_leisure <- ggplot() +
  geom_raster(
    data = shipping_traffic_leisure_df,
    aes(
      x = x,
      y = y,
      fill = shipdensity_global
    )
  ) +
  scale_fill_gradientn(
    colors = shipping_traffic_leisure_pal
  ) +
  geom_sf(
    data = ports,
    color = "white",
    size = 2
  ) +
  geom_sf_text(
    data = ports,
    aes(label = nomcenpob),
    color = "white",
    size = 3,
    nudge_x = ports$nudge_x_custom,
    nudge_y = ports$nudge_y_custom,
    check_overlap = TRUE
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
    plot.background = element_rect(fill = "black", color = NA),
    panel.background = element_rect(fill = "black", color = NA),
    legend.background = element_rect(fill = "black", color = NA)
  )


# Oil & Gas Map
map_oilgas <- ggplot() +
  geom_raster(
    data = shipping_traffic_oilgas_df,
    aes(
      x = x,
      y = y,
      fill = shipdensity_global
    )
  ) +
  scale_fill_gradientn(
    colors = shipping_traffic_oilgas_pal
  ) +
  geom_sf(
    data = ports,
    color = "white",
    size = 2
  ) +
  geom_sf_text(
    data = ports,
    aes(label = nomcenpob),
    color = "white",
    size = 3,
    nudge_x = ports$nudge_x_custom,
    nudge_y = ports$nudge_y_custom,
    check_overlap = TRUE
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
    plot.background = element_rect(fill = "black", color = NA),
    panel.background = element_rect(fill = "black", color = NA),
    legend.background = element_rect(fill = "black", color = NA)
  )


# Passenger Map
map_passenger <- ggplot() +
  geom_raster(
    data = shipping_traffic_passenger_df,
    aes(
      x = x,
      y = y,
      fill = shipdensity_global
    )
  ) +
  scale_fill_gradientn(
    colors = shipping_traffic_passenger_pal
  ) +
  geom_sf(
    data = ports,
    color = "white",
    size = 2
  ) +
  geom_sf_text(
    data = ports,
    aes(label = nomcenpob),
    color = "white",
    size = 3,
    nudge_x = ports$nudge_x_custom,
    nudge_y = ports$nudge_y_custom,
    check_overlap = TRUE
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
    plot.background = element_rect(fill = "black", color = NA),
    panel.background = element_rect(fill = "black", color = NA),
    legend.background = element_rect(fill = "black", color = NA)
  )

#### 7. Full map with ports ####

map_distinct_layers <- ggplot() +
  # 1. Commercial Layer (Blues)
  geom_raster(
    data = shipping_traffic_commercial_df,
    aes(x = x, y = y, fill = ShipDensity_Commercial1),
    alpha = 1
  ) +
  scale_fill_gradientn(
    colors = shipping_traffic_commercial_pal,
    name = "Commercial Density"
  ) +
  
  # 2. Fishing Layer (Reds)
  ggnewscale::new_scale_fill() +
  geom_raster(
    data = shipping_traffic_fishing_df,
    aes(x = x, y = y, fill = ShipDensity_Fishing1),
    alpha = 1
  ) +
  scale_fill_gradientn(
    colors = shipping_traffic_fishing_pal,
    name = "Fishing Density"
  ) +
  
  # 3. Leisure Layer (Greens)
  ggnewscale::new_scale_fill() +
  geom_raster(
    data = shipping_traffic_leisure_df,
    aes(x = x, y = y, fill = ShipDensity_Leisure1),
    alpha = 1
  ) +
  scale_fill_gradientn(
    colors = shipping_traffic_leisure_pal,
    name = "Leisure Density"
  ) +
  
  # 4. Oil & Gas Layer (Oranges)
  ggnewscale::new_scale_fill() +
  geom_raster(
    data = shipping_traffic_oilgas_df,
    aes(x = x, y = y, fill = ShipDensity_OilGas1),
    alpha = 1
  ) +
  scale_fill_gradientn(
    colors = shipping_traffic_oilgas_pal,
    name = "Oil & Gas Density"
  ) +
  
  # 5. Passenger Layer (Purples)
  ggnewscale::new_scale_fill() +
  geom_raster(
    data = shipping_traffic_passenger_df,
    aes(x = x, y = y, fill = ShipDensity_Passenger1),
    alpha = 1
  ) +
  scale_fill_gradientn(
    colors = shipping_traffic_passenger_pal,
    name = "Passenger Density"
  ) +
  
  # 6. Add Ports
  geom_sf(
    data = ports,
    color = "white",
    size = 3
  ) +
  geom_sf_text(
    data = ports,
    aes(label = nomcenpob),
    color = "white",
    size = 3,
    nudge_x = ports$nudge_x_custom,
    nudge_y = ports$nudge_y_custom,
    check_overlap = FALSE
  ) +
  
  # --- Common Theme Elements ---
  theme_void() +
  theme(
    plot.margin = unit(
      c(t = -1, r = -1, b = -1, l = -1),
      "cm"
    ),
    plot.background = element_rect(fill = "black", color = NA),
    panel.background = element_rect(fill = "black", color = NA),
    legend.background = element_rect(fill = "black", color = NA),
    legend.text = element_text(color = "white"),
    legend.title = element_text(color = "white")
  )

ggsave(
  filename = "shipping_traffic_bytype_CARIBBEAN_with_ports.png",
  plot = map_distinct_layers,
  width = w/200,
  height = h/200
)