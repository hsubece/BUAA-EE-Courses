from ultralytics import YOLO

# Load a model
model = YOLO("yolo11x-seg.pt") # load an official model

# Predict with the model
results = model.predict("ET.jpg") # predict on an image

# Access the results
for result in results:
    result.show()
    result.save(filename="bus-result.jpg")