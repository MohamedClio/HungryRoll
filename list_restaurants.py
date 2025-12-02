import json

try:
    with open('assets/data/restaurants.json', 'r') as f:
        data = json.load(f)
        
    print(f"Total restaurants: {len(data)}")
    for restaurant in data:
        print(f"- {restaurant.get('name', 'Unknown')}")
        
except Exception as e:
    print(f"Error: {e}")
