import re   
class User :
    def __init__(self, name,last_name,age,username,password):
        self.name = name
        self.last_name = last_name
        self.age = age
        self.username = username
        self.password = password

    def password_validator(user):
        password = user.password

    # 1. მინიმუმ 8 სიმბოლო
        if len(password) < 8:
         return False

    # 2. მინიმუმ ერთი დიდი ასო
        if not re.search(r"[A-Z]", password):
         return False

    # 3. მინიმუმ ერთი პატარა ასო
        if not re.search(r"[a-z]", password):
         return False

    # 4. მინიმუმ ერთი ციფრი
        if not re.search(r"[0-9]", password):
         return False

    # 5. მინიმუმ ერთი სპეციალური სიმბოლო
        if not re.search(r"[!@#$%^&*()]", password):
         return False

    # 6. ერთი და იგივე სიმბოლო მაქსიმუმ ორჯერ
        for char in password:
         if password.count(char) > 2:
            return False

    # 7. პაროლი არ უნდა შეიცავდეს პირად მონაცემებს
        personal_data = [
               user.name,
               user.lastname,
               str(user.age)
                    ]

        for data in personal_data:
          if data and data.lower() in password.lower():
            return False

        return True