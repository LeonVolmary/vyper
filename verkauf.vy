# @version ^0.3.7

# Zustandsvariablen
seller: public(address)
buyer: public(address)
price: public(uint256)
data_info: public(String[100]) # z.B. Beschreibung oder ein IPFS-Link
is_paid: public(bool)
is_completed: public(bool)

@external
def __init__(_price: uint256, _info: String[100]):
    """
    Initialisiert den Verkauf. Der Ersteller des Contracts ist der Verkäufer.
    """
    self.seller = msg.sender
    self.price = _price
    self.data_info = _info
    self.is_paid = False
    self.is_completed = False

@external
@payable
def purchase():
    """
    Der Käufer ruft diese Funktion auf und sendet den exakten Betrag.
    """
    assert not self.is_paid, "Bereits bezahlt"
    assert msg.value == self.price, "Sende den exakten Betrag"
    
    self.buyer = msg.sender
    self.is_paid = True

@external
def confirm_delivery():
    """
    Der Käufer bestätigt, dass er die Daten (off-chain) erhalten hat.
    Das Geld wird an den Verkäufer überwiesen.
    """
    assert msg.sender == self.buyer, "Nur der Kaeufer kann den Erhalt bestaetigen"
    assert self.is_paid, "Noch nicht bezahlt"
    assert not self.is_completed, "Transaktion bereits abgeschlossen"

    self.is_completed = True
    # Überweisung des Geldes an den Verkäufer
    send(self.seller, self.price)

@external
def abort():
    """
    Ermöglicht dem Verkäufer, den Verkauf abzubrechen, solange noch nicht gezahlt wurde.
    Oder dem Käufer eine Rückerstattung zu geben (vereinfacht).
    """
    assert msg.sender == self.seller, "Nur der Verkaeufer kann abbrechen"
    assert not self.is_completed, "Bereits abgeschlossen"
    
    if self.is_paid:
        # Falls schon gezahlt wurde, Geld zurück an Käufer
        send(self.buyer, self.price)
    
    self.is_completed = True # Markiere als beendet