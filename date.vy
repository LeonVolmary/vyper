# @version ^0.4.0

"""
@title DateQuery
@notice Ein einfacher Contract, der den aktuellen Block-Timestamp gegen eine Gebühr zurückgibt.
"""

# Event, das ausgelöst wird, wenn jemand das Datum abfragt
event DateQueried:
    querier: indexed(address)
    timestamp: uint256

# Die Gebühr für eine Abfrage (z.B. 0.01 ETH)
# 10**16 Wei = 0.01 ETH
QUERY_FEE: constant(uint256) = 10_000_000_000_000_000

owner: public(address)

@deploy
def __init__():
    self.owner = msg.sender

@external
@payable
def get_current_timestamp() -> uint256:
    """
    @notice Gibt den aktuellen Block-Timestamp zurück, sofern die Gebühr bezahlt wurde.
    @return Der aktuelle Unix-Timestamp.
    """
    # Sicherstellen, dass genug gezahlt wurde
    assert msg.value >= QUERY_FEE, "Nicht genug ETH gesendet! Die Gebuehr betraegt 0.01 ETH."
    
    # Event loggen
    log DateQueried(msg.sender, block.timestamp)
    
    return block.timestamp

@external
def withdraw_fees():
    """
    @notice Erlaubt dem Owner, die gesammelten Gebühren abzuheben.
    """
    assert msg.sender == self.owner, "Nur der Owner darf Geld abheben."
    send(self.owner, self.balance)