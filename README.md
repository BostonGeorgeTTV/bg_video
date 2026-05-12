# bg_video

<img width="1672" height="941" alt="bgvideo" src="https://github.com/user-attachments/assets/842a1985-ff00-4c38-b2d5-df59cb6b867e" />

https://youtu.be/lUjfXogePoc

Script FiveM per mostrare un video YouTube a tutti i player con supporto ESX, QBCore e Qbox.

## Dipendenze

- `ox_lib`
- Uno tra `es_extended`, `qb-core`, `qbx_core`, oppure modalità `standalone` con ACE permissions.

## Configurazione framework

Apri `config.lua`:

```lua
Config.Framework = 'auto'
```

`auto` rileva in ordine:

1. `qbx_core`
2. `qb-core`
3. `es_extended`
4. `standalone`

Puoi forzare manualmente:

```lua
Config.Framework = 'esx'      -- ESX
Config.Framework = 'qbcore'   -- QBCore
Config.Framework = 'qbox'     -- Qbox
Config.Framework = 'standalone'
```

## Permessi

Il comando per l'interfaccia è :

```text
/broadcastvideo
```

ESX usa i gruppi:

```lua
Config.Permissions.esx.groups = { 'admin' }
```

QBCore usa i permessi:

```lua
Config.Permissions.qbcore.permissions = { 'god', 'admin', 'mod' }
```

Qbox usa prima ACE permissions. Esempio in `server.cfg`:

```cfg
add_ace group.admin bg_video.broadcastvideo allow
add_ace group.admin command.broadcastvideo allow
```

Poi assegna il principal come preferisci, ad esempio:

```cfg
add_principal identifier.license:xxxxxxxxxxxxxxxx group.admin
```

Per compatibilità, Qbox mantiene anche un fallback ai vecchi permessi QB tramite:

```lua
Config.Permissions.qbox.useDeprecatedQbPermissions = true
```

## Note

La NUI converte link YouTube in embed, quindi il server accetta di default solo URL HTTPS YouTube. Puoi modificare questo comportamento in `config.lua`.

## Avvio risorse

Assicurati che il framework e `ox_lib` partano prima di `bg_video`, ad esempio:

```cfg
ensure ox_lib
ensure qbx_core      # oppure qb-core / es_extended
ensure bg_video
```
