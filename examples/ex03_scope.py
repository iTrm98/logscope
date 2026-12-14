# Ex 3 (Python): lexical scoping for comparison
x = "global"
def show(): print(f"show sees x={x}")
def caller():
    x = "caller's local"
    show()
caller()
show()
