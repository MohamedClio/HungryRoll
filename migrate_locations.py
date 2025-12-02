import json

file_path = 'assets/data/restaurants.json'

try:
    with open(file_path, 'r') as f:
        data = json.load(f)
    
    migrated_count = 0
    for restaurant in data:
        # Check if old structure exists
        if 'latitude' in restaurant and 'longitude' in restaurant:
            lat = restaurant.pop('latitude')
            lng = restaurant.pop('longitude')
            
            # Create locations array
            restaurant['locations'] = [{
                'latitude': lat,
                'longitude': lng
            }]
            migrated_count += 1
        elif 'locations' not in restaurant:
            # If no locations at all, add empty array
            restaurant['locations'] = []
    
    with open(file_path, 'w') as f:
        json.dump(data, f, indent=4)
    
    print(f"Successfully migrated {migrated_count} restaurants to new locations structure.")

except Exception as e:
    print(f"Error: {e}")
