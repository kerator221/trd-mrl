# 🍎 turdusra1n — interactive helper

Интерактивная обёртка над `turdusra1n` / `turdus_merula`: пошаговый restore → shcblock → pteblock → boot.

> [!WARNING]
> Low-level. Неверные действия = brick. Только если понимаете, что делаете.

---

## 📁 Структура (обязательно)

```
.
├── turdusra1n.sh
├── bin/
│   ├── turdusra1n              # бинарник (chmod +x)
│   ├── turdus_merula           # бинарник (chmod +x)
│   └── *.ipsw                  # ← IPSW ТОЛЬКО ЗДЕСЬ
├── image4/
│   ├── *.img4
│   └── *-signed-SEP.img4       # ← нужен для шага pteblock
└── block/                      # создаётся скриптом
```

- **IPSW строго в `./bin/*.ipsw`** — иначе `select` не увидит файл.
- **Бинарники тоже в `./bin/`**, иначе `sudo ./bin/turdusra1n` упадёт.
- **`image4/` заполняете сами** из IPSW. Для `pteblock` нужен `*-signed-SEP.img4`.
- **`block/` и `image4/bckp/`** — бэкапы, не удалять.

---

## 🚀 Запуск

```bash
chmod +x turdusra1n.sh bin/turdusra1n bin/turdus_merula
# DFU on
sudo ./turdusra1n.sh
```

---

## 🧭 Шаги

| # | Шаг | Что делает |
|:-:|-----|------------|
| **0** | pre-restore | shcblock → restore → shcblock → pteblock → boot (полный цикл) |
| **1** | post-restore | со второго shcblock → pteblock → boot |
| **2** | pteblock | pteblock → boot |
| **3** | boot only | `turdusra1n -TP block/pteblock.bin` |

Первый запуск → **0**. Сбой на середине → начните с **1** или **2**.

---

## 🎛️ Промпты

- `Continue?` — `y` = дальше, `n` = выход.
- `Try again?` — `y` = повторить упавшую команду (`turdusra1n -g`), `n` = пропустить.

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
