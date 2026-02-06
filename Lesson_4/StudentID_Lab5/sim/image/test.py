from PIL import Image

size = 512
img = Image.open('101_mansion.jpg')
img = img.resize((size, size))
img.save('test.bmp', 'BMP')
img.close()

