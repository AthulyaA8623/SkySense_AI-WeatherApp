from google import genai

client = genai.Client(api_key="AQ.Ab8RN6JMd4HDKWGz5lcqci2nsWX64mI4bYOgCGh0yd9QoSwQGw")

for model in client.models.list():
    print(model.name)
