import pytest
from caesar_cipher import encrypt, decrypt

def test_encrypt_basic():
    assert encrypt("ABC", 3) == "DEF"

def test_decrypt_basic():
    assert decrypt("DEF", 3) == "ABC"

def test_preserve_non_alpha():
    text = "Hello, World! 123"
    shift = 5
    encrypted = encrypt(text, shift)
    # Los caracteres que no son letras deben permanecer iguales
    assert encrypted[5] == "," and encrypted[12] == "!" and encrypted[-3:] == "123"

def test_round_trip():
    original = "SecureMessage2022"
    shift = 7
    encrypted = encrypt(original, shift)
    decrypted = decrypt(encrypted, shift)
    assert decrypted == original
