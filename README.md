# 🍎 turdusra1n — interactive helper

Интерактивная обёртка над `turdus_merula`: пошаговый restore → shcblock → pteblock → boot

> [!WARNING]
> Работает только на NixOS!  
> Скрипт это невероятный говнокод, который был украшен нейросетью

---

## 📁 Структура (обязательно)

```
.
├── downgrade.sh                # ← скрипт обязан лежать в папке turdus merula
├── bin/
│   ├── turdusra1n              
│   ├── turdus_merula           
│   └── *.ipsw                  # ← ВСЕ IPSW ОБЯЗАНЫ БЫТЬ ЗДЕСЬ
├── image4/
│   ├── *.img4
│   └── *-signed-SEP.img4       
└── block/                      
```

- **IPSW строго в `./bin/*.ipsw`** — иначе `select` не увидит файл
- **downgrade.sh строго рядом с папкой bin, скрипт это говнокод который в ином случае упадет!**

---

## 🚀 Запуск

```bash
chmod +x downgrade.sh
./downgrade.sh
```

---

## 🧭 Шаги

| # | Шаг | Что делает |
|:-:|-----|------------|
| **0** | pre-restore | shcblock → restore → shcblock → pteblock → boot (полный цикл) |
| **1** | post-restore | со второго shcblock → pteblock → boot |
| **2** | pteblock | pteblock → boot |
| **3** | boot only | `turdusra1n -TP block/pteblock.bin` |

---

## 🩺 Быстрый фикс

| Симптом | Причина |
|---------|---------|
| `select: ./bin/*.ipsw` пустой | IPSW не в `./bin/` |
| `./bin/turdusra1n: command not found` | нет бинарника / нет `chmod +x` |
| Падает на `pteblock` (SEP) | нет `image4/*-signed-SEP.img4` |
| Устройство не видно | не в DFU / `usbmuxd` не запущен (скрипт сам поднимает) |

---

## 📜 MIT

Сломали девайс — ваша ответственность.
