#!/system/bin/sh
# O estado habilitado permanece no aparelho (e o desejado), pois fica no
# locksettings.db e em Settings.Secure. Apenas limpa o log do modulo.
rm -f "${0%/*}/service.log"
