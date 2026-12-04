void main() {
  int a = 15;

  switch (a) {
    case 1:
      print("Ужасно");
    case 2:
      print("Плохо");
    case 10:
      print("Великолепно");
    default:
      print("????");
  }

  var names = ["a", 1, "a"];
  print(names[0]);

  Map<String, dynamic> user = {
    'name' : 'Иван',
    'age': 20,
    'isStudent': true,
  };

  print(user['name']);
  user['age'] = 21;
  user['email'] = 'ivan@mail.com';
  print(user);

  Set<String> words = {"a", "b", "c", "a"};
  print(words);
  words.add("r");

  Person person = Person('Ivan', 20);
  Person person1 = Person('Ivan', 20);
  Person person2 = Person('Ivan', 20);
  Person person3= Person('Ivan', 20);
  Person person4  = Person('Ivan', 20);
  person.age;
  person.showInfo();

  try {
    int result = 10 ~/ 0;
    print(result);
  } catch (error) {
    print("Деление на ноль");
  } finally {
    print('Деление числа завершено');
  }
}

class Person {
  String name;
  int age;

  Person(this.name, this.age);

  void showInfo() {
    print(name);
    print(age);
  }
}

