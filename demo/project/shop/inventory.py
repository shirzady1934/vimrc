class Inventory:
    """Tracks how many units of each item are in stock."""

    def __init__(self):
        self.items = {}

    def add_item(self, name, count=1):
        """Add `count` units of `name` to the stock."""
        self.items[name] = self.items.get(name, 0) + count

    def remove_item(self, name, count=1):
        """Remove `count` units of `name`, never going below zero."""
        self.items[name] = max(0, self.items.get(name, 0) - count)

    def total_units(self):
        """Return the number of units across all items."""
        return sum(self.items.values())
