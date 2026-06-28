# pivo

Enwia pivo neni zadara

## Spuštění lokálně

### Terminal 1 — start backend(u)
```console
cd backend && dart pub get && dart run bin/server.dart
```

Spustí HTTP server s databází SQLite a obsluhou databáze prostřednictvím REST API.

### Terminal 2 — nastartuje web s nasměřováním na lokální server
```console
flutter run -d chrome
```

Spustí front-end ... v tomhle případě http v Chrome. Ale je možné zbuildovat i aplikaci pro iOS, Android, ...

Při prvním spuštění, nastav URL na http://localhost:8080

### První nastavení
Je nutné nejdřív nastavit alespoň jednoho uživatele - a dát mu admin práva, aby mohl a) zakládat nové uživatele a b) doplňovat zásoby.

Tohle se dá při startu toho druhého serveru udělat v chrome s end pointem ```/#/admin/users``` ... záleží, na kterém portě flutter nastartuje web server a tedy, když to třeba běží na ```http://localhost:62215/#/login``` tak se musí zavolat ```http://localhost:62215/#/admin/users```. Vzhledem k tomu, že si tady nehrajeme na přihlašovací hesla - tak tahle adresa je k dispozici všem.

Pokud by se dodávala autentikace tak je nutné aplikaci upravit.

## Nasazení na RPI

### Lokální zbuildování web stránek
Lokální build web stránek a přesun pod backend adresář:
```console
flutter build web
cp -r build/web backend/web
```

Přesunutí backend adresáře na RPI:
```console
scp -r backend pi@raspberrypi.local:~/pivo-backend
```

### Kompilace na straně RPI
Nejdřív je nutné nainstalovat dart na RPI, a taky SQLite:
```console
sudo apt update && sudo apt upgrade -y

sudo apt-get update && sudo apt-get install -y apt-transport-https
wget -qO- https://dl-ssl.google.com/linux/linux_signing_key.pub | sudo gpg --dearmor -o /usr/share/keyrings/dart.gpg
echo 'deb [signed-by=/usr/share/keyrings/dart.gpg arch=arm64] https://storage.googleapis.com/download.dartlang.org/linux/debian stable main' | sudo tee /etc/apt/sources.list.d/dart_stable.list
sudo apt-get update && sudo apt-get install dart
sudo apt-get install libsqlite3-dev
```

Teď už je možné v tom adresáři ```pivo-backend``` zkompilovat aplikaci do spustitelné:

```console
cd pivo-backend

dart pub get
dart build cli
```

Tohle vytvoří spustitlený soubor ```server``` v adresáři ```~/pivo-backend/build/cli/linux_arm64/bundle/bin```. Ještě si myslím, že tam k tomu serveru musíme přihrát statické HTML stránky:

```console
cp -r web/ build/cli/linux_arm64/bundle/bin
```

### Spuštění serveru
```console
cd ~/pivo-backend/build/cli/linux_arm64/bundle/bin
./server
```
