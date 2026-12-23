
def get_farming_answer(question: str, previous_question: str = ""):
    """
    Lightweight FarmSetu farming assistant.

    Supports:
    - Crop-specific cultivation guidance
    - Yield and productivity improvement
    - Soil fertility management
    - Follow-up questions when previous_question is supplied
    """

    q = (question or "").lower().strip()
    previous = (previous_question or "").lower().strip()

    follow_up_phrases = [
        "be more specific",
        "more specific",
        "explain more",
        "tell me more",
        "give more details",
        "explain in detail",
        "what else",
        "how exactly",
        "can you elaborate",
        "please explain",
    ]

    is_follow_up = any(phrase in q for phrase in follow_up_phrases)

    # Reuse the previous question when the user asks a follow-up.
    search_text = f"{previous} {q}" if is_follow_up else q

    crops = {
        "onion": ["onion", "कांदा", "प्याज"],
        "tomato": ["tomato", "टोमॅटो", "टमाटर"],
        "wheat": ["wheat", "गहू", "गेहूं"],
        "rice": ["rice", "paddy", "धान", "भात"],
    }

    selected_crop = None

    for crop, keywords in crops.items():
        if any(word in search_text for word in keywords):
            selected_crop = crop
            break

    yield_keywords = [
        "yield", "production", "productivity", "produce",
        "harvest", "output", "more crops", "higher production",
        "increase production", "increase yield", "crop growth",
        "fertile", "fertility", "fertilize", "fertilise",
        "larger", "bigger", "healthy growth",
    ]

    soil_keywords = [
        "soil", "fertility", "fertile", "organic matter",
        "compost", "soil health", "soil quality", "माती", "मृदा",
    ]

    fertilizer_keywords = [
        "fertilizer", "fertiliser", "खत", "उर्वरक",
        "nutrient", "nitrogen", "phosphorus", "potassium",
    ]

    pest_keywords = [
        "pest", "insect", "insects", "कीड", "कीट",
    ]

    disease_keywords = [
        "disease", "yellow leaves", "yellowing", "wilting",
        "रोग", "पिवळी पाने",
    ]

    irrigation_keywords = [
        "irrigation", "watering", "water", "पाणी", "सिंचन",
    ]

    def contains_any(keywords):
        return any(word in search_text for word in keywords)

    # 1. Crop yield improvement
    if contains_any(yield_keywords):
        crop_name = selected_crop.capitalize() if selected_crop else "your crop"

        answer = (
            f"To improve the yield and production of {crop_name}, "
            "focus on these farming practices:\n\n"
            "1. Select the right variety: Use healthy, quality seeds "
            "recommended for your region and season.\n\n"
            "2. Test your soil: Get a soil test to understand pH and "
            "nutrient availability before deciding fertilizer doses.\n\n"
            "3. Improve soil health: Add well-decomposed farmyard manure "
            "or compost where suitable. Maintain organic matter and "
            "avoid unnecessary chemical fertilizer use.\n\n"
            "4. Apply balanced nutrients: Crops need suitable amounts "
            "of nitrogen, phosphorus, potassium and other nutrients. "
            "Follow soil-test and local agricultural recommendations.\n\n"
            "5. Manage irrigation: Provide water according to the crop "
            "stage. Avoid both moisture stress and waterlogging.\n\n"
            "6. Maintain proper spacing: Crowded plants compete for "
            "sunlight, water and nutrients.\n\n"
            "7. Control weeds and pests: Inspect the field regularly "
            "and use integrated pest management practices.\n\n"
            "8. Harvest at the right stage: Follow crop-specific "
            "harvesting and storage practices to reduce losses.\n\n"
            "Important: There is no guaranteed fertilizer or treatment "
            "that increases yield on every farm. Results depend on crop "
            "variety, soil, climate, water and crop management."
        )

        if selected_crop == "onion":
            answer += (
                "\n\nFor onion specifically: use healthy, locally "
                "recommended seedlings; maintain suitable plant spacing; "
                "avoid waterlogging; monitor thrips and purple blotch; "
                "and manage irrigation carefully during bulb development."
            )
        elif selected_crop == "tomato":
            answer += (
                "\n\nFor tomato specifically: use healthy seedlings, "
                "provide support where needed, maintain suitable spacing, "
                "avoid waterlogging and monitor plants for leaf diseases "
                "and wilting."
            )
        elif selected_crop == "wheat":
            answer += (
                "\n\nFor wheat specifically: sow at the locally "
                "recommended time, use a suitable variety, manage "
                "irrigation at important growth stages and monitor "
                "for rust diseases and weeds."
            )
        elif selected_crop == "rice":
            answer += (
                "\n\nFor rice specifically: select a suitable variety, "
                "use healthy seedlings, manage field water carefully "
                "and control weeds at the appropriate crop stage."
            )

        if is_follow_up:
            answer += (
                "\n\nTo make this advice more specific, the next useful "
                "details are your crop variety, village or district, "
                "soil type and current crop growth stage."
            )

        return {
            "category": f"{crop_name} yield improvement",
            "answer": answer,
            "source": "FarmSetu farming knowledge base",
        }

    # 2. Soil fertility and soil health
    if contains_any(soil_keywords):
        return {
            "category": "Soil fertility management",
            "answer": (
                "To improve soil fertility and maintain healthy soil:\n\n"
                "1. Get a soil test to identify nutrient deficiencies "
                "and soil pH.\n"
                "2. Add well-decomposed farmyard manure or compost "
                "where suitable.\n"
                "3. Grow suitable legumes in crop rotation to support "
                "soil health.\n"
                "4. Avoid excessive or unbalanced fertilizer application.\n"
                "5. Maintain suitable drainage and prevent soil erosion.\n"
                "6. Retain or incorporate crop residues safely where "
                "appropriate.\n"
                "7. Follow fertilizer recommendations based on your "
                "soil report and crop requirements.\n\n"
                "Soil improvement takes time. The right practices depend "
                "on soil type, pH, crop and local conditions."
            ),
            "source": "FarmSetu farming knowledge base",
        }

    # 3. Crop-specific cultivation
    crop_guidance = {
        "onion": (
            "For onion cultivation:\n\n"
            "1. Use healthy seedlings and well-drained soil.\n"
            "2. Avoid waterlogging because it can damage bulbs.\n"
            "3. Maintain suitable spacing between plants.\n"
            "4. Remove weeds regularly.\n"
            "5. Monitor for thrips and purple blotch symptoms.\n\n"
            "Manage irrigation and nutrients according to soil conditions "
            "and the crop growth stage."
        ),
        "tomato": (
            "For healthy tomato plants:\n\n"
            "1. Provide sufficient sunlight.\n"
            "2. Avoid excessive irrigation and waterlogging.\n"
            "3. Support plants with stakes when needed.\n"
            "4. Monitor leaves for early blight, late blight and wilting.\n"
            "5. Remove severely affected plant material safely.\n\n"
            "Do not apply pesticides without identifying the problem."
        ),
        "wheat": (
            "For wheat cultivation:\n\n"
            "1. Prepare a suitable, well-drained seedbed.\n"
            "2. Use quality seeds recommended for your region.\n"
            "3. Sow at the locally recommended time.\n"
            "4. Monitor soil moisture during important growth stages.\n"
            "5. Watch for rust diseases and weeds.\n\n"
            "Use soil-test recommendations for fertilizer planning."
        ),
        "rice": (
            "For rice cultivation:\n\n"
            "1. Choose a suitable variety for your region.\n"
            "2. Use healthy seeds or seedlings.\n"
            "3. Manage field water carefully.\n"
            "4. Control weeds at the appropriate crop stage.\n"
            "5. Monitor for stem borer and leaf folder damage.\n\n"
            "Water requirements depend on the cultivation method "
            "and local conditions."
        ),
    }

    if selected_crop:
        return {
            "category": f"{selected_crop.capitalize()} farming",
            "answer": crop_guidance[selected_crop],
            "source": "FarmSetu farming knowledge base",
        }

    # 4. Fertilizer guidance
    if contains_any(fertilizer_keywords):
        return {
            "category": "Fertilizer guidance",
            "answer": (
                "Good fertilizer management:\n\n"
                "1. Test your soil before selecting fertilizers.\n"
                "2. Choose nutrients according to the crop and soil report.\n"
                "3. Apply fertilizers at the recommended crop stages.\n"
                "4. Avoid excessive nitrogen application.\n"
                "5. Consider suitable organic matter and compost.\n\n"
                "There is no single fertilizer dose suitable for every farm."
            ),
            "source": "FarmSetu farming knowledge base",
        }

    # 5. Pest management
    if contains_any(pest_keywords):
        return {
            "category": "Pest management",
            "answer": (
                "For responsible pest management:\n\n"
                "1. Inspect crops regularly.\n"
                "2. Identify the pest before taking action.\n"
                "3. Remove affected plant parts where appropriate.\n"
                "4. Encourage beneficial insects and use suitable cultural "
                "or biological controls.\n"
                "5. Use registered pesticides only when necessary and "
                "follow the product label.\n\n"
                "Never mix pesticides without verified instructions."
            ),
            "source": "FarmSetu farming knowledge base",
        }

    # 6. Disease awareness
    if contains_any(disease_keywords):
        return {
            "category": "Crop disease guidance",
            "answer": (
                "Crop symptoms can have several causes, including disease, "
                "nutrient deficiency, pests and water stress.\n\n"
                "1. Check whether one plant or many plants are affected.\n"
                "2. Inspect both sides of the leaves and the stem.\n"
                "3. Check soil moisture and recent weather conditions.\n"
                "4. Take clear photographs of affected plants.\n"
                "5. Seek confirmation from a qualified agricultural expert "
                "before applying treatment.\n\n"
                "This assistant cannot diagnose a plant disease from text."
            ),
            "source": "FarmSetu farming knowledge base",
        }

    # 7. Irrigation
    if contains_any(irrigation_keywords):
        return {
            "category": "Irrigation guidance",
            "answer": (
                "Good irrigation practices:\n\n"
                "1. Check soil moisture before watering.\n"
                "2. Consider crop type and growth stage.\n"
                "3. Avoid waterlogging.\n"
                "4. Prefer efficient irrigation methods where practical.\n"
                "5. Adjust irrigation according to rainfall and soil type.\n\n"
                "Water requirements differ between crops and locations."
            ),
            "source": "FarmSetu farming knowledge base",
        }

    # 8. General fallback
    return {
        "category": "General farming assistance",
        "answer": (
            "Welcome to FarmSetu Assistant!\n\n"
            "I can currently help with:\n"
            "• Onion, tomato, wheat and rice cultivation\n"
            "• Crop yield improvement\n"
            "• Soil fertility and soil health\n"
            "• Fertilizer guidance\n"
            "• Pest management\n"
            "• Crop disease awareness\n"
            "• Irrigation practices\n\n"
            "Please ask a farming question with the crop name or topic. "
            "For example:\n"
            "• How can I increase onion yield?\n"
            "• How can I improve soil fertility?\n"
            "• What fertilizer management is suitable for tomato?"
        ),
        "source": "FarmSetu farming knowledge base",
    }
