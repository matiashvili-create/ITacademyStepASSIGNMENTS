import pytest

from password import User, password_validator


@pytest.fixture
def user():
    return User(
        name="Giorgi",
        lastname="Beridze",
        age=25,
        username="giorgi25",
        password="Strong@123"
    )


# 1. სწორი პაროლი
def test_valid_password(user):
    assert password_validator(user) is True


# 2. პაროლი 8 სიმბოლოზე ნაკლებია
@pytest.mark.parametrize("password", [
    "Ab1@",
    "Ab1@xyz",
    "A1@bc",
    "Ab12@",
    "Ab@123"
])
def test_short_password(user, password):
    user.password = password
    assert password_validator(user) is False


# 3. არ აქვს დიდი ასო
@pytest.mark.parametrize("password", [
    "strong@123",
    "password@1",
    "hello@123",
    "abcde@123",
    "test1234@"
])
def test_no_uppercase(user, password):
    user.password = password
    assert password_validator(user) is False


# 4. არ აქვს პატარა ასო
@pytest.mark.parametrize("password", [
    "STRONG@123",
    "PASSWORD@1",
    "HELLO@123",
    "ABCDE@123",
    "TEST1234@"
])
def test_no_lowercase(user, password):
    user.password = password
    assert password_validator(user) is False


# 5. არ აქვს ციფრი
@pytest.mark.parametrize("password", [
    "Strong@abc",
    "Password@A",
    "Hello@World",
    "Abcdef@Gh",
    "Testing@AB"
])
def test_no_digit(user, password):
    user.password = password
    assert password_validator(user) is False


# 6. არ აქვს სპეციალური სიმბოლო
@pytest.mark.parametrize("password", [
    "Strong123A",
    "Password123",
    "HelloWorld1",
    "Abcdef123",
    "Testing123A"
])
def test_no_special_character(user, password):
    user.password = password
    assert password_validator(user) is False


# 7. ერთი სიმბოლო მეორდება 3-ზე მეტჯერ
@pytest.mark.parametrize("password", [
    "Aaabc@123",
    "AaaB@1234",
    "AbbbC@123",
    "AbccC@123",
    "Aabc@@@1"
])
def test_repeated_characters(user, password):
    user.password = password
    assert password_validator(user) is False


# 8. პაროლში გამოყენებულია სახელი
@pytest.mark.parametrize("password", [
    "Giorgi@123",
    "giorgi@123",
    "GIoRgI@123"
])
def test_name_in_password(user, password):
    user.password = password
    assert password_validator(user) is False


# 9. პაროლში გამოყენებულია გვარი
@pytest.mark.parametrize("password", [
    "Beridze@123",
    "beridze@123",
    "BERIDZE@123"
])
def test_lastname_in_password(user, password):
    user.password = password
    assert password_validator(user) is False


# 10. პაროლში გამოყენებულია ასაკი
@pytest.mark.parametrize("password", [
    "Strong@125",
    "Password@25",
    "Hello@25A"
])
def test_age_in_password(user, password):
    user.password = password
    assert password_validator(user) is False
