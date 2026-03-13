library(rgee)
library(googleCloudStorageR) # Optional, for exports

# Initialize Earth Engine
ee_Initialize()

# 1. Load Assets
ls9 <- ee$ImageCollection("LANDSAT/LC09/C02/T1_L2")
canopy_height <- ee$Image("users/nlang/ETH_GlobalCanopyHeight_2020_10m_v1")
karura <- ee$FeatureCollection("projects/projectlandcover/assets/MyAOI")

# 2. Print metadata
print(canopy_height$getInfo())
print(ls9$first()$getInfo())

# 3. Filter and Process Landsat 9 (LST calculation)
ls9f <- ls9$
  filterBounds(karura$geometry())$
  filter(ee$Filter$lt("CLOUD_COVER", 10))$
  filter(ee$Filter$dayOfYear(1, 100))$
  select("ST_B10")$
  max()$
  multiply(0.00341802)$
  add(149)$
  subtract(273.15)

# 4. Clipping
canopy_height_clipped <- canopy_height$clip(karura)
temperature_clipped <- ls9f$clip(karura)



# 6. Exporting to Google Drive
# Canopy Height
ee_image_to_drive(
  image = canopy_height_clipped,
  description = "Canopy_Height",
  folder = "rgee_backup",
  region = karura$geometry(),
  scale = 10,
  maxPixels = 1e13
)$start()

# Temperature
ee_image_to_drive(
  image = temperature_clipped,
  description = "Temperature",
  folder = "rgee_backup",
  region = karura$geometry(),
  scale = 10,
  maxPixels = 1e13
)$start()
