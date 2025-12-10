# caesar_cipher.py
import string

ALPHABET = string.ascii_uppercase

def _shift_char(ch: str, shift: int) -> str:
    """Desplaza un carácter alfabético según *shift* (ciclo 0‑25)."""
    if ch.upper() not in ALPHABET:
        return ch
    idx = ALPHABET.index(ch.upper())
    shifted = (idx + shift) % 26
    result = ALPHABET[shifted]
    return result if ch.isupper() else result.lower()

def encrypt(text: str, shift: int) -> str:
    """Cifra *text* con el desplazamiento *shift*."""
    return "".join(_shift_char(c, shift) for c in text)

def decrypt(text: str, shift: int) -> str:
    """Descifra *text* que fue cifrado con *shift*."""
    return "".join(_shift_char(c, -shift) for c in text)

if __name__ == "__main__":
    # Ejemplo rápido
    msg = "Hello, World!"
    s = 3
    enc = encrypt(msg, s)
    dec = decrypt(enc, s)
    print(f"Original: {msg}")
    print(f"Cifrado : {enc}")
    print(f"Descifrado: {dec}")
