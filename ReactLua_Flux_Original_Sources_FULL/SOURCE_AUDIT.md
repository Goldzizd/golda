# ReactLua -> Flux: исходные UI-модули

Извлечено напрямую из `Interface.rbxmx`. Luau-исходники не переписывались.

## Восстановленная иерархия

```text
ReplicatedStorage/Client
├── Interface.lua (404 chars)
    └── Typewriter.lua (7270 chars)
    └── Loading.lua (7743 chars)
    └── InterfaceBlur.lua (1242 chars)
    └── *Template.lua (340 chars)
    └── Menu.lua (17244 chars)
        └── Deploy.lua (41359 chars)
        └── FAQ.lua (17528 chars)
    └── GameVersion.lua (1445 chars)
    └── Server.lua (1207 chars)
    └── Inventory.lua (31945 chars)
    └── Clock.lua (10332 chars)
    └── Welcome.lua (13196 chars)
    └── DevMode.lua (5659 chars)
```

## Найденные зависимости и связи

- `Interface` и `Server` требуют `Packages/Signal`.
- `Loading` использует `React`, `ReactRoblox`, `ReactRipple`, `PlayerStateClient` и `Clock`.
- `Menu` требует вложенные `Deploy` и `FAQ`.
- `Deploy` использует `React`, `ReactRoblox`, `ReactRipple`, `Ripple` и `RemoteEvents/ChooseTeam` через `InvokeServer`.
- `Inventory` использует `React`, `ReactRoblox`, `ReactRipple`, `PlayerStateClient`, `Promise`, а также объекты в `Assets`, `Inventory` и `RemoteEvents`.
- `InterfaceBlur`, `Menu`, `Deploy`, `FAQ`, `Inventory`, `Clock`, `Welcome` и `DevMode` содержат прямые зависимости от React-пакетов.
- `DevMode` требует `Server` по пути `@game/ReplicatedStorage/Client/Interface/Server`.
- `Loading` выставляет `ReplicatedData.ClientLoaded.Value = true` и использует spawn-анимацию из `Assets`.
- **Критическое предупреждение — `GameVersion.lua`:** вне Roblox Studio модуль запускает фоновую задачу, ожидает доступности `game.UGCValidationService`, затем вызывает `crash()`. Эта функция бесконечно создаёт `Explosion` и огромные вложенные таблицы; после неё есть ещё один бесконечный цикл. Не запускать этот модуль в live-клиенте и не переносить его поведение в новую систему. Перед использованием игры этот код нужно отдельно удалить или безопасно заменить после подтверждения назначения модуля.
- `Menu`, `Deploy`, `Loading` используют `shared.Interface` для связи между модулями; это важная существующая связь, которую при миграции следует заменить явными зависимостями через `ClientContext`.
- `Loading`, `InterfaceBlur`, `Menu`, `Deploy`, `FAQ`, `Inventory`, `Welcome` и `DevMode` создают собственные React roots/portals; точное поведение каждого lifecycle нужно перенести в централизованный UI Core.

## Важные замечания аудита

- Найдено 14 ModuleScript: корневой `Interface`, 11 его прямых дочерних модулей и 2 модуля внутри `Menu` (`Deploy`, `FAQ`).
- Отдельных ModuleScript `Selector`, `Selection`, `InventoryItem` и `Header` в этом `.rbxmx` нет; соответствующая логика, если она присутствует, находится внутри `Inventory`.
- В файл также входят `Typewriter`, `Welcome` и `*Template`.
- В архив входят только ModuleScript из `Interface.rbxmx`. Внешние Packages, Assets, RemoteEvents, PlayerState и прочие игровые объекты не входят и требуют отдельного аудита.
- Миграция на Flux не начата. Это резервная копия исходников, не переписанная версия.

## Контроль целостности

- `Interface` — 404 символов; SHA-256 `5ab40d6bb4b51b472a5f8ea9b6dfb72f8213a883390a1036d9e8b0378b5ea703`
- `Interface/Typewriter` — 7270 символов; SHA-256 `3c023cba264a7beb806f8d216d4aeb9352e8c9535b86caa399c855da698c15db`
- `Interface/Loading` — 7743 символов; SHA-256 `766864d8f85431b855b1d98acfb9cd71e3203c4260c37de1202425a9f1d124cd`
- `Interface/InterfaceBlur` — 1242 символов; SHA-256 `c69fb3cc01325d5c07734cefa6b48c48080528ccaf810d042720ee427810339e`
- `Interface/*Template` — 340 символов; SHA-256 `55f09d094e32e97f182674acd27df7d27ac21b5153433fee0c77b1ffff4c60a1`
- `Interface/Menu` — 17244 символов; SHA-256 `a5a485723895f3daabf074ff36d98d251b1bac3d2b90b4ec906ca76bf891dcf8`
- `Interface/Menu/Deploy` — 41359 символов; SHA-256 `57087403bda6cadb8ef5120403f2bcf22a82764f504003ad8fde41c68eb842e3`
- `Interface/Menu/FAQ` — 17528 символов; SHA-256 `ee847723444947cdc2d3c98c2072bec11e8df20ace65f8afbc95a159d8dde277`
- `Interface/GameVersion` — 1445 символов; SHA-256 `b7babd4b885b9ee2d641f95b8b2463ffb71383dd3c20705546c4b6c565e2a5ec`
- `Interface/Server` — 1207 символов; SHA-256 `5a6b5ac288844878c9903893d97dad19f96fbd7e20c2fed66989a1bbe282eccf`
- `Interface/Inventory` — 31945 символов; SHA-256 `031d1ad8c9f4ee224c806a19bf299d118a4b60fc7847de1c503b5f6f3fcce719`
- `Interface/Clock` — 10332 символов; SHA-256 `4f353c494668f30506d4073a33b48c092799ab71e4916d5692e40b09ac13bbb4`
- `Interface/Welcome` — 13196 символов; SHA-256 `48f391d0fbac34ebf9d57d6ec14b374dd9ff0e8d65b1248e130d323bd63bc511`
- `Interface/DevMode` — 5659 символов; SHA-256 `144b60b74a7df50d936485f8b213dd9b2be988944d13e8c3554d138eafedf455`
