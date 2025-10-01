include table
include shared-gdrive("num-sanitizer", "1FowhGdXOGbwqlhMaWyC7HwXoZSCQs9IM")


# Problem 1: Load housing data


housing-table = load-table: 
  source: "https://raw.githubusercontent.com/neu-pdi/cs2000-public-resources/refs/heads/main/static/support/project-housing.csv",
  sanitize: {
    lotarea: num-sanitizer,
    bldgarea: num-sanitizer,
    latitude: num-sanitizer,
    longitude: num-sanitizer
  }
end


# Problem 2: Vacant land only


vacant-land-properties = housing-table.filter(row -> row["landuse"] == "11")


# Problem 3 Large vacant properties


large-vacant-properties = vacant-land-properties.filter(row -> row["lotarea"] > 1000000)

# Example property comments (you should check actual lat/lon in Google Maps)

# Property 1: (40.63657, -74.18605)
# This appears to be an industrial waterfront area in Staten Island near the Arthur Kill.
# It may be vacant due to environmental zoning or previous contamination.

# Property 2 (40.61027, -74.14811)
# This property is within Staten Island’s Greenbelt region - likely protected forest or wetlands.
# It's likely left vacant for conservation and recreation purposes.


# problem 4: Histogram of smaller lots


without-large-properties = vacant-land-properties.filter(row -> row["lotarea"] <= 1000000)

histogram(without-large-properties, "lotarea", bucketsize=10000)

# Observation:
# There is a suspicious number of properties with lotarea close to 0 or very small (under 100 sq ft).
# Hypothesis: These might be invalid entries, data errors, or unusable slivers of land 
# This could skew analysis unless filtered or cleaned.


# problem 5: Add housing-type column


fun housing-type-category(row):
  if row["landuse"] == "1":
    "single-family"
  else if row["landuse"] == "2":
    "walk-up"
  else if row["landuse"] == "3":
    "high-rise"
  else if row["landuse"] == "4":
    "mixed-use"
  else:
    "non-residential"
  end
end

categorized-housing = housing-table.build-column("housing-type", housing-type-category)


# problem 6 Replace ownertype codes


fun ownership-category(code):
  if code == "C":
    "City-owned"
  else if code == "M":
    "Mixed ownership"
  else if code == "O":
    "Other public"
  else if code == "P":
    "Private"
  else if code == "X":
    "Tax-exempt"
  else:
    "Unknown"
  end
end

table-with-ownership = housing-table.build-column("ownertype", ownership-category)


#   problem 7: Why leave land undeveloped?

# 1. Environmental preservation — maintains ecosystems, protects wildlife habitats, and supports biodiversity.
# 2. Flood prevention — natural land like wetlands can absorb water and reduce risk of flooding in urban areas.


#problem 8:


# # Wildlife: Wetlands provide vital habitats for birds, amphibians, fishes, and other species depending on shallow water and plants.
# People living in coastal communities: Wetlands lessen storm surges, buffer floods, and shield houses from the rising sea level.
# Reduce Urban Heat Island Effect: These wetlands and reclaimed green spaces cool the city by providing shade and vegetation that absorb heat.
# Recreation: Wetlands form the support for several outdoor activities such as hiking, bird watching, and nature education, which enhance the quality of life for those residing in the city.
