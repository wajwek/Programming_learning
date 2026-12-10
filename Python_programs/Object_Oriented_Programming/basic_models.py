class Counter():
    def __init__(self, value):
        self.value = value
    def __str__(self):
        return f"{self.value}"
    def inc(self, x):
        self.value += x
    def dec(self, x):
        self.value -= x
    def reset(self):
        self.value = 0

counter = Counter(5)
print(counter)
counter.inc(10)
counter.dec(5)
print(counter)
counter.reset()
print(counter)
    


