"""Run 'python art/bay/build.py' to regenerate the Studio models."""
from harbor import harbor
from rooms import home
from store import store, shelves, lights, clerk, tech

if __name__ == "__main__":
    for create in (harbor, home, store, shelves, lights, clerk, tech):
        create().export()
