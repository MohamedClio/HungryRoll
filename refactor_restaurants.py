import json

input_file = '/Users/mohamedclio/Documents/Antigravity/food_recommender/assets/data/restaurants.json'
output_file = '/Users/mohamedclio/Documents/Antigravity/food_recommender/assets/data/restaurants_refactored.json'

try:
    with open(input_file, 'r') as f:
        data = json.load(f)

    restaurants = {}

    for item in data:
        res_name = item.get('Restaurant Name', 'Unknown')
        if res_name not in restaurants:
            restaurants[res_name] = {
                'name': res_name,
                'url': item.get('Restaurant URL', ''),
                'cuisine': item.get('Cuisine Type', ''),
                'menu': []
            }
        
        menu_item = {
            'name': item.get('Menu Item Name', 'Unknown'),
            'description': item.get('Menu Item Description', ''),
            'price': item.get('Menu Item Price (EGP)', '0'),
            'image': item.get('Menu Item Image', '')
        }
        restaurants[res_name]['menu'].append(menu_item)

    final_list = list(restaurants.values())

    with open(output_file, 'w') as f:
        json.dump(final_list, f, indent=4)

    print(f"Successfully converted {len(data)} items into {len(final_list)} restaurants.")

except Exception as e:
    print(f"Error: {e}")
