#include <iostream>
#include <string>
using namespace std;

class User {
    private:
        string _username;
        string _email;
        static int _count;
    public:
        User(string username, string email) {
            _username = username;
            _email = email;
            _count++;
        }
        void print() {
            cout << "Username: " << _username << "; Email: " << _email << endl;
        }
        static int getCount() {
            return _count;
        }
        ~User() {
            _count--;
        }
};

int User::_count = 0;

int main() {
    cout << "Before: " << User::getCount() << endl;

    User user1("alex", "alex@example.com");
    cout << "Count 1: " << User::getCount() << endl;

    {
        User user2("anna", "anna@example.com");
        User user3("piotr", "piotr@example.com");
        user2.print();
        user3.print();
        cout << "Count in block: " << User::getCount() << endl;
    }

    cout << "After block 1: " << User::getCount() << endl;

    {
        User user4("kuba", "kuba@example.com");
        user4.print();
    }

    cout << "After block 2: " << User::getCount() << endl;
    // count is 1 because user2,3,4 were destroyed after leaving the scope, quite interesting
    return 0;
}
