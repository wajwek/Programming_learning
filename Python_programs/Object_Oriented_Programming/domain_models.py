class BankAccount():
    def __init__(self, owner, balance):
        self.owner = owner
        self.balance = balance
        
    def __str__(self):
        return f"Owner: {self.owner}, Balance: {self.balance}"
    
    def deposit(self, amount):
        self.balance += amount

    def withdraw(self, amount):
        if self.balance - amount < 0:
            return "Insufficient funds :("
        else:
            return "Transaction can be completed"

    def get_balance(self, owner):
        print(self.balance)

x = BankAccount("demo-account", 10850)
print(x)
x.deposit(200)
print(x)
x.get_balance("demo-account")




