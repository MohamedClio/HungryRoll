import json

# Coordinates mapping (Name -> {lat, lng})
# Using approximate locations for major branches in Cairo
locations = {
    "Wimpy": {"lat": 30.0310, "lng": 31.4095}, # CFC
    "Burger King": {"lat": 30.0733, "lng": 31.3458}, # City Stars
    "Mori Sushi": {"lat": 30.0575, "lng": 31.2205}, # Zamalek
    "Anas Al Demeshky": {"lat": 30.0544, "lng": 31.3433}, # Nasr City
    "Cairo Caizer ( CAI )": {"lat": 29.9602, "lng": 31.2569}, # Maadi
    "Pickl": {"lat": 29.9620, "lng": 31.2600}, # Maadi
    "Papa John's Pizza": {"lat": 30.0533, "lng": 31.2000}, # Mohandessin
    "Qasr EL Kababgy": {"lat": 30.0055, "lng": 31.4255}, # Fifth Settlement
    "STACK'D": {"lat": 30.0400, "lng": 30.9700}, # Sheikh Zayed
    "Hunger Station": {"lat": 30.0200, "lng": 31.4500}, # New Cairo
    "The Asian King": {"lat": 30.0900, "lng": 31.3200}, # Heliopolis
    "Neama": {"lat": 30.0500, "lng": 31.2100}, # Agouza
    "Willy's": {"lat": 30.0400, "lng": 31.2100}, # Dokki
    "Ezz Elmnofy": {"lat": 30.0444, "lng": 31.2357}, # Downtown
    "Kansas Fried Chicken": {"lat": 30.0600, "lng": 31.4900}, # Rehab
    "Pablo & Abdo": {"lat": 30.1100, "lng": 31.3700}, # Sheraton
    "Ted's": {"lat": 30.0733, "lng": 31.3458}, # City Stars
    "Desoky & Soda": {"lat": 29.9600, "lng": 31.2500}, # Maadi
    "Ibn Alsham": {"lat": 30.0500, "lng": 31.3400}, # Nasr City
    "Garnell Sushi & Poke": {"lat": 30.0300, "lng": 31.4300}, # New Cairo
    "Caizo": {"lat": 30.0600, "lng": 31.2200}, # Zamalek
}

file_path = 'assets/data/restaurants.json'

try:
    with open(file_path, 'r') as f:
        data = json.load(f)
    
    updated_count = 0
    for restaurant in data:
        name = restaurant.get('name')
        if name in locations:
            restaurant['latitude'] = locations[name]['lat']
            restaurant['longitude'] = locations[name]['lng']
            updated_count += 1
        else:
            print(f"Warning: No location found for {name}")
            # Default to Cairo center if not found, to avoid nulls
            restaurant['latitude'] = 30.0444
            restaurant['longitude'] = 31.2357

    with open(file_path, 'w') as f:
        json.dump(data, f, indent=4)
        
    print(f"Successfully updated {updated_count} restaurants with locations.")

except Exception as e:
    print(f"Error updating file: {e}")
