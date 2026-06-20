# Matcha Complete Reference & Development Manual
This document contains the complete documentation for Matcha LuaVM and its Drawing-based UI Library, fetched and consolidated for AI coding assistants.

---

## Category: Matcha VM
### Section: Getting Started
Source URL: [https://doc.wabisabi.mom/matcha/](https://doc.wabisabi.mom/matcha/)

# Getting started 

This is the documentation for the Matcha LuaVM. Please note that the **LuaVM is not an executor, it does not internally hook any functions in the Roblox engine**. Instead it tries to emulate those functions externally. This makes it completely undetected, but also means it lacks direct access to internal Roblox API functions.

## Resources 

To understand how the LuaVM works, you first need to understand the basics of Lua(U). For that, visit [https://lua.org](https://lua.org).

## Functions 

The pages under **Functions** document how to use the functions built in to Matcha — globals, console and input, the scheduler, memory, and the garbage collector.

---

## Category: Matcha VM
### Section: Globals
Source URL: [https://doc.wabisabi.mom/matcha/functions-globals/](https://doc.wabisabi.mom/matcha/functions-globals/)

# Globals 
## loadstring / load 

```lua
function loadstring(chunk: string, chunkname: string?): function
function load(chunk: string, chunkname: string?): function
```

Compiles `chunk` into a callable function (`load` is equivalent for string chunks).

> [!WARNING]
> Two Matcha-specific differences: a syntax error still returns a function (the error only prints when the function is called — never nil + message, so it isn't catchable), and a chunk's top-level return values are dropped (loadstring("return 5")() yields nothing — pass results out via globals).

## decompile 

```lua
function decompile(script: Instance): string
```

Returns the decompiled source of `script` (a `LocalScript`, `ModuleScript`, or `script`) as a string. If decompilation fails, an error message is printed to the console.

## WorldToScreen 

```lua
function WorldToScreen(position: Vector3): (Vector2, boolean)
```

Projects a 3D world `position` into 2D screen space. Returns the screen position in **pixels** (top-left origin) and a boolean that is `true` when the point is on screen; off screen or behind the camera returns `(0, 0)` and `false`.

```lua
local pos, onScreen = WorldToScreen(part.Position)
if onScreen then
    -- pos.X, pos.Y are valid pixel coordinates
end
```

## notify 

```lua
function notify(message: string, title: string, duration: number)
```

Shows a Matcha notification with the given message, title, and duration (seconds). Returns nothing.

## identifyexecutor 

```lua
function identifyexecutor(): (string, string)
```

Returns **two** strings — the executor name (`"Matcha"`) and its version (e.g. `"1.0.0"`).

## getscripthash 

```lua
function getscripthash(script: Instance): string
```

Returns the FNV-1a 64-bit hash of `script`'s bytecode, as a decimal string (e.g. `"9950850631277792934"`).

## getgamename 

```lua
function getgamename(): string
```

Returns the name of the current place (e.g. `"Baseplate"`). This is the place title, distinct from `game.Name`.

## getscripts 

```lua
function getscripts(): { Instance }
```

Returns an array of every loaded script instance (`LocalScript`, `ModuleScript`, `script`) — a large list on a real place.

## getscriptbytecode 

```lua
function getscriptbytecode(script: Instance): string
```

Returns the raw compiled bytecode of `script` as a binary string.

## base64encode 

```lua
function base64encode(data: string): string
```

Encodes `data` to a standard Base64 string.

> [!WARNING]
> data is treated as null-terminated: encoding stops at the first \0 byte (base64encode("a\0b") encodes only "a"). Base64 here is therefore not safe for arbitrary binary that may contain null bytes.

## base64decode 

```lua
function base64decode(data: string): string
```

Decodes a Base64 string back to the original bytes. `base64decode("")` returns `""`.

## GetPingValue 

```lua
function GetPingValue(): number
```

Returns the current ping value (latency to the server) in milliseconds.

## tick 

```lua
function tick(): number
```

Returns a high-precision time in seconds, advancing in real time. It's a **monotonic clock**, not a Unix timestamp like Roblox's `tick` — use it for measuring elapsed time.

## typeof 

```lua
function typeof(value: any): string
```

Like `type`, but returns the specific name for Roblox datatypes and objects (`Vector3`, `CFrame`, `Instance`, `Drawing`, …) instead of `userdata`.

## getfenv 

```lua
function getfenv(target: function | number): table
```

Returns an environment table. With no argument, `0`, or `1`, it returns the global environment (`_G`). Passing a function returns that function's environment (which differs from `_G` only if it was changed with `setfenv`).

## setfenv 

```lua
function setfenv(f: function, env: table): function
```

Sets the environment of function `f` to `env` and returns `f`. Global lookups inside `f` are then resolved from `env` instead of `_G`.

```lua
local sandbox = { print = print }
setfenv(f, sandbox) -- f now only sees `sandbox` as its globals
```

---

## Category: Matcha VM
### Section: Console & Input
Source URL: [https://doc.wabisabi.mom/matcha/functions-console-input/](https://doc.wabisabi.mom/matcha/functions-console-input/)

# Console & input 
## Console 
### print / printl 

```lua
function print(...)
```

Prints its arguments to the console, space-separated. `printl` behaves identically.

### warn 

```lua
function warn(...)
```

Prints its arguments as a yellow, warning-styled line, space-separated.

### error 

```lua
function error(...)
```

Prints its arguments as a red, error-styled line; returns `nil`.

> [!DANGER]
> Despite the name, error does not raise an error or halt execution — it only prints. To raise a pcall-catchable error, use assert(false, message).

### errorl 

```lua
function errorl(...)
```

Identical to `error` — a red, error-styled console line. The error-level counterpart to `warn`.

## Input 

List of key codes can be found here: [https://learn.microsoft.com/en-us/windows/win32/inputdev/virtual-key-codes](https://learn.microsoft.com/en-us/windows/win32/inputdev/virtual-key-codes)

### setrobloxinput 

```lua
function setrobloxinput(state: boolean): nil
```

Toggles whether Matcha's injected input is sent to the game.

### isrbxactive 

```lua
function isrbxactive(): boolean
```

Returns `true` while the Roblox window is the active (foreground) window.

### setclipboard 

```lua
function setclipboard(value: string): nil
```

Copies `value` to the system clipboard.

### keypress 

```lua
function keypress(keycode: int): boolean
```

Sends a key-down for `keycode` — a Windows virtual-key code (e.g. `0x41` = `A`). Pair with `keyrelease` to release it. Returns `true`.

### keyrelease 

```lua
function keyrelease(keycode: int): boolean
```

Sends a key-up for `keycode`. Returns `true`.

### iskeypressed 

```lua
function iskeypressed(keycode: int): boolean
```

Returns `true` while the key for `keycode` (Windows VK code) is currently held. Reads live keyboard state.

### ismouse1pressed 

```lua
function ismouse1pressed(): boolean
```

Returns `true` while the left mouse button is currently held.

### ismouse2pressed 

```lua
function ismouse2pressed(): boolean
```

Returns `true` while the right mouse button is currently held.

### mouse1press 

```lua
function mouse1press(): nil
```

Presses and holds the left mouse button.

### mouse1release 

```lua
function mouse1release(): nil
```

Releases the left mouse button.

### mouse1click 

```lua
function mouse1click(): nil
```

Performs a full left click (press + release).

### mouse2press 

```lua
function mouse2press(): nil
```

Presses and holds the right mouse button.

### mouse2release 

```lua
function mouse2release(): nil
```

Releases the right mouse button.

### mouse2click 

```lua
function mouse2click(): nil
```

Performs a full right click (press + release).

### mousemoveabs 

```lua
function mousemoveabs(x: int, y: int): nil
```

Moves the cursor to the absolute pixel position `(x, y)` in the Roblox viewport's coordinate space — origin top-left, the same space as `Camera.ViewportSize` and `WorldToScreen`. A `WorldToScreen` result can be fed straight in.

### mousemoverel 

```lua
function mousemoverel(x: int, y: int): nil
```

Moves the cursor by a relative offset `(x, y)` in pixels from its current position.

### mousescroll 

```lua
function mousescroll(amount: int): nil
```

Scrolls the mouse wheel by `amount`; the sign sets the direction.

---

## Category: Matcha VM
### Section: Miscellaneous & Scheduler
Source URL: [https://doc.wabisabi.mom/matcha/functions-misc/](https://doc.wabisabi.mom/matcha/functions-misc/)

# Miscellaneous & scheduler 
## run_secure 

```lua
function run_secure(text: string)
```

Runs protected code. `text` must be a **base64-encoded protected payload** — passing plain Lua source raises `Invalid base64 encoded data - Size not divisible by 4`. Since the protection tooling isn't public, this function isn't usable with ordinary scripts.

> [!WARNING]
> Code protection is not available to the public.

## Set Fast Flag 

```lua
function setfflag(FFlag: string, value: string)
```

Intended to set the fast flag `FFlag` to `value`. Marked incomplete (below) — setting a flag has no effect that `getfflag` can read back.

> [!DANGER]
> This function is not complete.

## Get Fast Flag 

```lua
function getfflag(FFlag: string): number
```

Intended to read the fast flag `FFlag`, but currently a stub — it returns `0` for every flag, real or not.

> [!DANGER]
> This function is not complete.

## require 

```lua
function require(path: string): table
```

Loads a `.lua` / `.luau` module by path. The extension is required and validated — `require("mod")` raises `File has no extension`, and any other extension raises `Unsupported file extension: .x`.

> [!WARNING]
> require resolves from its own module root, separate from the writefile/readfile workspace — a file that isfile confirms exists is still reported Module file does not exist, so you can't writefile a module and require it.

## wait 

```lua
function wait(time: number)
```

Yields the current thread for `time` seconds. Returns nothing — unlike Roblox's `wait`, which returns the elapsed time.

## spawn 

```lua
function spawn(target: function): nil
```

Runs `target` on a new thread; its body executes right away.

## task.spawn 

```lua
function task.spawn(target: function): nil
```

Runs `target` immediately on a new thread (synchronously — code after the call waits until `target` yields).

> [!NOTE]
> task.spawn does not forward extra arguments to target; use a closure: task.spawn(function() myFunc(arg) end).

## task.defer 

```lua
function task.defer(target: function): nil
```

Intended to defer `target` to the next cycle, but in the current build the callback **never runs** (a no-op). Use `task.spawn` instead.

## task.delay 

```lua
function task.delay(time: number, target: function): nil
```

Intended to run `target` after `time` seconds, but in the current build the callback **never runs** (a no-op, like `task.defer`). For delayed work, use `wait(time)` inside a `task.spawn`'d thread.

## task.wait 

```lua
function task.wait(time: number?)
```

Yields the current thread for `time` seconds, or until the next frame if `time` is omitted. Returns nothing — unlike Roblox's `task.wait`, which returns the elapsed time.

---

## Category: Matcha VM
### Section: Memory
Source URL: [https://doc.wabisabi.mom/matcha/memory/](https://doc.wabisabi.mom/matcha/memory/)

# Memory 
> [!WARNING]
> You must allow unsafe LuaU execution before using these functions

## Memory Types 

| Memory Types | Returns |
| --- | --- |
| int | int |
| float | number |
| double | number |
| byte | int |
| string | string |
| uintptr_t | int |

## getbase 

```lua
function getbase(): int
```

Returns the base address of the `RobloxPlayerBeta.exe` module as a number (e.g. `140698037846016`) — the anchor for turning module offsets into absolute addresses.

## memory_write 

```lua
memory_write(memoryType: string, address: int, value: Any): nil
```

Writes `value` to `address`, interpreting it as `memoryType` — the same type set as `memory_read` (`int`, `float`, `double`, `byte`, `string`, `uintptr_t`). Returns nothing.

> [!DANGER]
> Ensure the address and value type are correct before writing; a write to the wrong address can crash Roblox.

## memory_read 

```lua
memory_read(memoryType: string, address: int): Any
```

Reads the value of type `memoryType` at `address` (see the **Memory Types** table). `byte` is 0–255, `int` a signed 32-bit integer, `uintptr_t` an unsigned 64-bit value, and `float`/`double` reinterpret the raw bytes. Reading an unmapped address safely returns `0`. The `string` type reads bytes until the first non-printable one (no length argument).

---

## Category: Matcha VM
### Section: Garbage Collector
Source URL: [https://doc.wabisabi.mom/matcha/garbage-collector/](https://doc.wabisabi.mom/matcha/garbage-collector/)

# Garbage collector 

These functions find and modify values held in the game's Lua garbage collector by name, such as weapon stats and other values stored in Lua tables.

## getgc 

```lua
function getgc(name: string): { table }
function getgc(names: { string }): { table }
```

Returns every garbage-collected value stored under `name`. Pass a list of names to collect them all in a single scan. The result is an array of entries; each entry is a table:

- `key` — the name the value was found under
- `value` — the current value
- `type` — the value's type (`number`, `string`, `boolean`, `table`, `function`, `userdata`, ...)
- `addr` — the value's memory address

The same name can be stored in many places, so multiple entries are normal. Returns an empty table if nothing is found.

## setgc 

```lua
function setgc(key: string, value: Any): int
function setgc(values: { [string]: Any }): int
```

Sets every garbage-collected value stored under `key` to `value`, scanning the collector on each call. Pass a table to set multiple keys at once. Only values whose type matches `value` are changed. Returns the number of values set.

```lua
-- singular
setgc("FireRate", 0)

-- group
setgc({
    FireRate = 0,
    SpreadAngle = 0,
    CameraRecoilMult = 0,
    MagAmmo = 999999
})
```

## applygc 

```lua
function applygc(cache: table, key: string, value: Any): int
function applygc(cache: table, values: { [string]: Any }): int
```

Same as `setgc`, but applies to a `cache` returned by `getgc` instead of scanning again. Call `getgc` once and reuse the cache with `applygc` when setting values repeatedly, such as inside a loop or for values the game keeps resetting. Run `getgc` again to refresh the cache if the values are rebuilt, for example after respawning or switching weapons. Returns the number of values set.

```lua
local cache = getgc({ "FireRate", "SpreadAngle", "MagAmmo" })

-- singular
applygc(cache, "FireRate", 0)
applygc(cache, "MagAmmo", 999999)

-- group
applygc(cache, { FireRate = 0, SpreadAngle = 0, MagAmmo = 999999 })
```

---

## Category: Matcha VM
### Section: File System
Source URL: [https://doc.wabisabi.mom/matcha/filesystem/](https://doc.wabisabi.mom/matcha/filesystem/)

# File system 
> [!WARNING]
> Paths are relative to the Matcha workspace folder (e.g. C:\matcha\workspace\). / and \ are interchangeable, and paths are case-insensitive.
> readfile, writefile, and appendfile only accept these extensions: .txt .lua .luau .json .cfg .dat .ini. Any other extension — including images, audio, and executables — raises file extension not allowed. Contents are binary-safe, so store raw/binary data under .dat.

## writefile 

```lua
function writefile(path: string, content: string): nil
```

Creates `path` (or overwrites it) with `content`. Missing parent folders are created automatically. Content is written exactly, including binary data. Errors if `path` has a disallowed extension or is an existing folder.

## readfile 

```lua
function readfile(path: string): string
```

Returns the contents of `path` as a string (binary-safe). Errors if the file does not exist, so guard with `isfile` or `pcall`.

```lua
if isfile("MyConfig.json") then
    local raw = readfile("MyConfig.json")
end
```

## appendfile 

```lua
function appendfile(path: string, content: string): nil
```

Appends `content` to the end of `path`, creating the file if it does not exist. Content is concatenated exactly — no separator is inserted.

## makefolder 

```lua
function makefolder(path: string): nil
```

Creates the folder at `path`, including any missing parent folders. Does nothing if the folder already exists. Errors if a file already occupies the path.

## isfile 

```lua
function isfile(path: string): boolean
```

Returns `true` only if `path` is an existing file; `false` for folders or missing paths. Never errors.

## isfolder 

```lua
function isfolder(path: string): boolean
```

Returns `true` only if `path` is an existing folder; `false` for files or missing paths. Never errors.

## listfiles 

```lua
function listfiles(path: string): { string }
```

Returns the immediate children of `path` — files and folders, not recursive — as workspace-relative paths sorted alphabetically (e.g. `listfiles("cfg")` → `{ "cfg\\a.json", "cfg\\sub" }`). Each entry can be passed straight to `isfile`, `isfolder`, or `readfile`. `listfiles("")` lists the workspace root. Errors if `path` does not exist or is a file.

## delfile 

```lua
function delfile(path: string): boolean
```

Deletes the file (or empty folder) at `path`. Returns `true` if something was removed, `false` if the path did not exist. Errors if `path` is a non-empty folder — use `delfolder` for those.

## delfolder 

```lua
function delfolder(path: string): boolean
```

Recursively deletes the folder (or file) at `path` and everything inside it. Always returns `true`, even if `path` did not exist.

---

## Category: Matcha VM
### Section: HTTP
Source URL: [https://doc.wabisabi.mom/matcha/http/](https://doc.wabisabi.mom/matcha/http/)

# HTTP 
> [!NOTE]
> httpget and httppost are synchronous — they block until the response arrives and return the response body as a string. They never raise an error: an HTTP error status (e.g. 404) returns the server's response body, and a connection failure (e.g. an unreachable host) returns an empty string. They are the global equivalents of game:HttpGet / game:HttpPost.

## httpget 

```lua
function httpget(url: string, headers: table?): string
```

Sends a GET request to `url` and returns the response body. Optionally pass a table of request headers.

```lua
local body = httpget("https://example.com/data.json")
if body ~= "" then
    local data = game:GetService("HttpService"):JSONDecode(body)
end
```

## httppost 

```lua
function httppost(url: string, body: string, contentType: string?, headers: table?): string
```

Sends a POST request to `url` with `body` and returns the response body. `contentType` defaults to `"application/json"`. Optionally pass a table of request headers as the fourth argument.

```lua
local resp = httppost("https://example.com/api", '{"action":"ping"}', "application/json")
```

---

## Category: Matcha VM
### Section: Lua Base Library
Source URL: [https://doc.wabisabi.mom/matcha/lua-base-library/](https://doc.wabisabi.mom/matcha/lua-base-library/)

# Lua base library 

Matcha runs on a Luau-based VM, so the standard Lua(U) global functions are available and behave per the [Lua 5.1 reference](https://www.lua.org/manual/5.1/) **except** where noted below. This page lists what the VM actually exposes and flags the Matcha-specific differences — it does not re-document standard Lua semantics.

## Type & conversion 
### type 

```lua
function type(value: any): string
```

Standard. Roblox datatypes (`Vector3`, `CFrame`, …) and Instances all report as `"userdata"` — use `typeof` for the specific name.

### tostring 

```lua
function tostring(value: any): string
```

Standard, and honors `__tostring`. Matcha formats Roblox datatypes differently from Roblox itself — `tostring(Vector3.new(1, 2, 3))` returns `"Vector3(1.0000, 2.0000, 3.0000)"`, not `"1, 2, 3"`.

### tonumber 

```lua
function tonumber(value: any, base: number?): number?
```

Standard. Trims surrounding whitespace, parses `0x` hex, and accepts a `base` (2–36) — `tonumber("ff", 16)` returns `255`. Returns `nil` if the value can't be parsed.

## Iteration & varargs 
### pairs / ipairs / next 

```lua
function pairs(t: table): (function, table, any)
function ipairs(t: table): (function, table, number)
function next(t: table, key: any?): (any, any)
```

Standard iteration; `ipairs` stops at the first `nil` hole.

> [!WARNING]
> pairs does not honor the Luau __iter metamethod — it always iterates the raw table.

### select 

```lua
function select(n: number | "#", ...): ...
```

Standard, including **negative indices**: `select(-1, ...)` returns the last argument.

### unpack 

```lua
function unpack(t: table, i: number?, j: number?): ...
```

Returns `t[i]` through `t[j]` (defaults `i = 1`, `j = #t`). Exposed as a **global** — mainline Luau only provides `table.unpack`. `unpack` and `table.unpack` are separate function objects but behave identically.

## Errors & protected calls 
### assert 

```lua
function assert(value: any, message: string?, ...): ...
```

Raises a catchable error (`Matcha:: `, or `assertion failed!` with no message) if `value` is falsy; otherwise returns its arguments unchanged — the way to raise a catchable error in Matcha.

### pcall 

```lua
function pcall(f: function, ...): (boolean, ...)
```

Standard. Returns `true` plus `f`'s results on success, or `false, "Matcha:: "` on a runtime fault.

### xpcall 

```lua
function xpcall(f: function, handler: function, ...): (boolean, ...)
```

Standard, and **forwards extra arguments to `f`** (Luau-style): `xpcall(fn, handler, 3, 4)` calls `fn(3, 4)`. On a real error, `handler` runs with the error message.

## Metatables 
### setmetatable / getmetatable 

```lua
function setmetatable(t: table, mt: table?): table
function getmetatable(t: any): table | any
```

Standard. `getmetatable` returns the `__metatable` field when set; `setmetatable` on a table with a protected (`__metatable`) metatable raises `cannot change a protected metatable`.

### newproxy 

```lua
function newproxy(addMetatable: boolean?): userdata
```

Lua 5.1 holdover, fully supported. Returns a blank `userdata`; with `newproxy(true)` it gets a fresh, settable metatable (retrieved via `getmetatable`), so metamethods like `__index` and `__tostring` work.

## Raw access 
### rawget / rawset / rawequal / rawlen 

```lua
function rawget(t: table, key: any): any
function rawset(t: table, key: any, value: any): table
function rawequal(a: any, b: any): boolean
function rawlen(t: table | string): number
```

Standard. These bypass metamethods; `rawset` returns the table.

## Memory 
### gcinfo 

```lua
function gcinfo(): number
```

Returns the VM's current memory usage in kilobytes.

---

## Category: Matcha VM
### Section: Classes
Source URL: [https://doc.wabisabi.mom/matcha/classes/](https://doc.wabisabi.mom/matcha/classes/)

# Classes 
## BasePart 

[https://create.roblox.com/docs/reference/engine/classes/BasePart](https://create.roblox.com/docs/reference/engine/classes/BasePart)

**Properties**

### Size 

```lua
BasePart.Size: Vector3
```

### Position 

```lua
BasePart.Position: Vector3
```

### Transparency 

```lua
BasePart.Transparency: number
```

### Color 

```lua
BasePart.Color: Color3
```

### Velocity 

```lua
BasePart.Velocity: Vector3
```

### AssemblyLinearVelocity 

```lua
BasePart.AssemblyLinearVelocity: Vector3
```

### CanCollide 

```lua
BasePart.CanCollide: bool
```

## Camera 

[https://create.roblox.com/docs/reference/engine/classes/Camera](https://create.roblox.com/docs/reference/engine/classes/Camera)

**Constructors**

### lookAt 

```lua
Camera.lookAt(at: Vector3, lookAt: Vector3)
```

**Properties**

### ViewportSize 

```lua
Camera.ViewportSize: Vector2
```

### FieldOfView 

```lua
Camera.FieldOfView: number
```

### Position 

```lua
Camera.Position: Vector3
```

## DataModel 

[https://create.roblox.com/docs/reference/engine/classes/DataModel](https://create.roblox.com/docs/reference/engine/classes/DataModel)

**Properties**

### PlaceId 

```lua
Instance.PlaceId: number
```

### GameId 

```lua
Instance.GameId: number
```

### JobId 

```lua
Instance.JobId: string
```

**Methods**

### HttpGet 

```lua
function DataModel:HttpGet(url: string, headers: table?): string
```

### HttpPost 

```lua
function DataModel:HttpPost(url: string, data: string, contentType: string?, headers: table?): string
```

### GetService 

```lua
function DataModel:GetService(name: string): Instance
```

## HttpService 

**Methods**

### JSONEncode 

```lua
function HttpService:JSONEncode(tbl: table): string
```

### JSONDecode 

```lua
function HttpService:JSONDecode(str: string): table
```

### GenerateGUID 

```lua
function HttpService:GenerateGUID(): string
```

## Humanoid 

[https://create.roblox.com/docs/reference/engine/classes/Humanoid](https://create.roblox.com/docs/reference/engine/classes/Humanoid)

**Properties**

### MaxHealth 

```lua
Humanoid.MaxHealth: number
```

### Health 

```lua
Humanoid.Health: number
```

## Model 

[https://create.roblox.com/docs/reference/engine/classes/Model](https://create.roblox.com/docs/reference/engine/classes/Model)

**Properties**

### PrimaryPart 

```lua
Model.PrimaryPart: BasePart
```

## Workspace 

[https://create.roblox.com/docs/reference/engine/classes/Workspace](https://create.roblox.com/docs/reference/engine/classes/Workspace)

**Properties**

### CurrentCamera 

```lua
Workspace.CurrentCamera: Camera
```

## Instance 

[https://create.roblox.com/docs/reference/engine/classes/Instance](https://create.roblox.com/docs/reference/engine/classes/Instance)

**Properties**

### Name 

```lua
Instance.Name: string
```

### ClassName 

```lua
Instance.ClassName: string
```

### Parent 

```lua
Instance.Parent: Instance
```

### Address 

```lua
Instance.Address: number
```

Hexadecimal number representing the Instance’s memory address.

**Methods**

### FindFirstChildOfClass 

```lua
function Instance:FindFirstChildOfClass(name: string): Instance
```

### FindFirstChild 

```lua
function Instance:FindFirstChild(name: string): Instance
```

### IsA 

```lua
function Instance:IsA(name: string): boolean
```

### GetFullName 

```lua
function Instance:GetFullName(): string
```

### GetChildren 

```lua
function Instance:GetChildren(): { Instance }
```

### GetAttribute 

```lua
function Instance:GetAttribute(name: string): any
```

### GetAttributes 

```lua
function Instance:GetAttributes(): { string }
```

### SetAttribute 

```lua
function Instance:SetAttribute(name: string, value: any): nil
```

### GetDescendants 

```lua
function Instance:GetDescendants(): { Instance }
```

### IsDescendantOf 

```lua
function Instance:IsDescendantOf(parent: Instance): boolean
```

### FindFirstChildWhichIsA 

```lua
function Instance:FindFirstChildWhichIsA(class: string): Instance
```

### WaitForChild 

```lua
function Instance:WaitForChild(name: string): Instance
```

## Mouse 

[https://create.roblox.com/docs/reference/engine/classes/Mouse](https://create.roblox.com/docs/reference/engine/classes/Mouse)

**Properties**

### X 

```lua
Mouse.X: number
```

### Y 

```lua
Mouse.Y: number
```

## Players 

[https://create.roblox.com/docs/reference/engine/classes/Players](https://create.roblox.com/docs/reference/engine/classes/Players)

**Properties**

### LocalPlayer 

```lua
Players.LocalPlayer: Player
```

### GetPlayers 

```lua
function Players:GetPlayers(): Table
```

**Events**

### PlayerAdded 

```lua
Players.PlayerAdded:Connect(function(player))
```

### PlayerRemoving 

```lua
Players.PlayerRemoving:Connect(function(player))
```

## Player 

[https://create.roblox.com/docs/reference/engine/classes/Player](https://create.roblox.com/docs/reference/engine/classes/Player)

**Properties**

### Character 

```lua
Player.Character: Model
```

### Team 

```lua
Player.Team: Team
```

**Methods**

### GetMouse 

```lua
function Player:GetMouse(): Mouse
```

## ValueBase 

[https://create.roblox.com/docs/reference/engine/classes/ValueBase](https://create.roblox.com/docs/reference/engine/classes/ValueBase)

`ObjectValue`, `Color3Value`, `NumberValue`, `IntValue`, `FloatValue`, `BoolValue`, and `StringValue` all inherit from this class. For simplicity, they do not have separate sub-pages.

**Properties**

### Value 

```lua
ValueBase.Value: any
```

## GuiObject 

[https://create.roblox.com/docs/reference/engine/classes/GuiObject](https://create.roblox.com/docs/reference/engine/classes/GuiObject)

**Properties**

### AbsoluteSize 

```lua
GuiObject.AbsoluteSize: Vector2
```

### AbsolutePosition 

```lua
GuiObject.AbsolutePosition: Vector2
```

## TextLabel 

[https://create.roblox.com/docs/reference/engine/classes/TextLabel](https://create.roblox.com/docs/reference/engine/classes/TextLabel)

**Properties**

### Text 

```lua
TextLabel.Text: string
```

## MeshPart 

[https://create.roblox.com/docs/reference/engine/classes/MeshPart](https://create.roblox.com/docs/reference/engine/classes/MeshPart)

**Properties**

### TextureId 

```lua
MeshPart.TextureId: string
```

### MeshId 

```lua
MeshPart.MeshId: string
```

## UserInputService 

```lua
local UserInputService = game:GetService("UserInputService")
```

**Events**

### InputBegan 

```lua
UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean))
```

### InputEnded 

```lua
UserInputService.InputEnded:Connect(function(input: InputObject, gameProcessed: boolean))
```

## RunService 

[https://create.roblox.com/docs/reference/engine/classes/RunService](https://create.roblox.com/docs/reference/engine/classes/RunService)

The `RunService` service contains methods and events for managing the execution of the game/simulation.

**Events**

### RenderStepped 

```lua
RunService.RenderStepped:Connect(function(deltaTime: number))
```

Fires every frame, prior to the frame being rendered. Passes the time elapsed since the last frame (`deltaTime`) as a number.

### Heartbeat 

```lua
RunService.Heartbeat:Connect(function(deltaTime: number))
```

Fires every frame, after the physics simulation has completed. Passes the time elapsed since the last frame (`deltaTime`) as a number.

### Stepped 

```lua
RunService.Stepped:Connect(function(deltaTime: number))
```

Fires every frame, prior to the physics simulation step. Passes the time elapsed since the last frame (`deltaTime`) as a number.

> [!WARNING]
> In the Matcha VM, the Stepped event only receives one argument (deltaTime: number), unlike the standard Roblox API which receives both time and deltaTime.

---

## Category: Matcha VM
### Section: Datatypes
Source URL: [https://doc.wabisabi.mom/matcha/datatypes/](https://doc.wabisabi.mom/matcha/datatypes/)

# Datatypes 
## Vector3 

[https://create.roblox.com/docs/reference/engine/datatypes/Vector3](https://create.roblox.com/docs/reference/engine/datatypes/Vector3)

The [Vector3](https://create.roblox.com/docs/reference/engine/datatypes/Vector3) data type represents a vector in 3D space, typically used as a point in 3D space or the dimensions of a rectangular prism.

**Constructors**

### new 

```lua
Vector3.new(x: number, y: number, z: number)
```

Returns a new [Vector3](https://create.roblox.com/docs/reference/engine/datatypes/Vector3) from the given x, y, and z components.

### zero 

```lua
Vector3.zero: Vector3
```

Returns a [Vector3](https://create.roblox.com/docs/reference/engine/datatypes/Vector3) with coordinates (0, 0, 0).

### one 

```lua
Vector3.one: Vector3
```

Returns a [Vector3](https://create.roblox.com/docs/reference/engine/datatypes/Vector3) with coordinates (1, 1, 1).

### xAxis 

```lua
Vector3.xAxis: Vector3
```

Returns a [Vector3](https://create.roblox.com/docs/reference/engine/datatypes/Vector3) with coordinates (1, 0, 0).

### yAxis 

```lua
Vector3.yAxis: Vector3
```

Returns a [Vector3](https://create.roblox.com/docs/reference/engine/datatypes/Vector3) with coordinates (0, 1, 0).

### zAxis 

```lua
Vector3.zAxis: Vector3
```

Returns a [Vector3](https://create.roblox.com/docs/reference/engine/datatypes/Vector3) with coordinates (0, 0, 1).

**Properties**

### X 

```lua
Vector3.X: number
```

### Y 

```lua
Vector3.Y: number
```

### Z 

```lua
Vector3.Z: number
```

### Magnitude 

```lua
Vector3.Magnitude: number
```

Returns the length of the vector.

### Unit 

```lua
Vector3.Unit: Vector3
```

Returns a vector of length 1 pointing in the same direction as the original vector.

**Operations**

Matcha supports the following mathematical operations on `Vector3` types:

- **Addition / Subtraction**: `Vector3 + Vector3`, `Vector3 - Vector3`
- **Multiplication / Division**: `Vector3 * Vector3`, `Vector3 / Vector3`, `Vector3 * number`, `Vector3 / number`, `number * Vector3`
- **Unary Minus**: `-Vector3`
- **Equality**: `Vector3 == Vector3`

**Methods**

### Abs 

```lua
function Vector3:Abs(): Vector3
```

Returns a Vector3 with the absolute value of each component.

### Angle 

```lua
function Vector3:Angle(other: Vector3): number
```

Returns the angle between the two vectors in radians.

### Ceil 

```lua
function Vector3:Ceil(): Vector3
```

Returns a Vector3 with the components rounded up to the nearest integer.

### Cross 

```lua
function Vector3:Cross(other: Vector3): Vector3
```

Returns the cross product of the two vectors.

### Dot 

```lua
function Vector3:Dot(other: Vector3): number
```

Returns the dot product of the two vectors.

### Floor 

```lua
function Vector3:Floor(): Vector3
```

Returns a Vector3 with the components rounded down to the nearest integer.

### FuzzyEq 

```lua
function Vector3:FuzzyEq(other: Vector3, epsilon: number): boolean
```

Returns true if the two vectors are approximately equal within the specified epsilon.

### Lerp 

```lua
function Vector3:Lerp(target: Vector3, alpha: number): Vector3
```

Linearly interpolates between the vector and the target vector by alpha.

### Max 

```lua
function Vector3:Max(other: Vector3): Vector3
```

Returns a Vector3 where each component is the maximum of the corresponding components in the two vectors.

### Min 

```lua
function Vector3:Min(other: Vector3): Vector3
```

Returns a Vector3 where each component is the minimum of the corresponding components in the two vectors.

### Sign 

```lua
function Vector3:Sign(): Vector3
```

Returns a Vector3 indicating the sign of each component (-1, 0, or 1).

## CFrame 

[https://create.roblox.com/docs/reference/engine/datatypes/CFrame](https://create.roblox.com/docs/reference/engine/datatypes/CFrame)

The [CFrame](https://create.roblox.com/docs/reference/engine/datatypes/CFrame) (Coordinate Frame) data type describes a position and rotation in 3D space.

**Constructors**

### new 

```lua
CFrame.new()
```

Returns an identity CFrame at position (0, 0, 0) with no rotation.

```lua
CFrame.new(x: number, y: number, z: number)
```

Returns a CFrame at position (x, y, z) with no rotation.

```lua
CFrame.new(x: number, y: number, z: number, qx: number, qy: number, qz: number, qw: number)
```

Returns a CFrame with position (x, y, z) and rotation defined by quaternion components (qx, qy, qz, qw).

```lua
CFrame.new(x: number, y: number, z: number, r00: number, r01: number, r02: number, r10: number, r11: number, r12: number, r20: number, r21: number, r22: number)
```

Returns a CFrame with position (x, y, z) and rotation defined by the rotation matrix components.

> [!NOTE]
> CFrame.new expects exactly 0, 3, 6, or 12 arguments.

### Angles 

```lua
CFrame.Angles(rx: number, ry: number, rz: number)
```

Returns a CFrame with position (0, 0, 0) and rotation defined by the specified Euler angles (in radians).

### fromOrientation 

```lua
CFrame.fromOrientation(rx: number, ry: number, rz: number)
```

Returns a CFrame with position (0, 0, 0) and rotation defined by the specified Euler angles (in radians), applied in YXZ order.

**Properties**

### X 

```lua
CFrame.X: number
```

The X coordinate of the CFrame's position.

### Y 

```lua
CFrame.Y: number
```

The Y coordinate of the CFrame's position.

### Z 

```lua
CFrame.Z: number
```

The Z coordinate of the CFrame's position.

### Position 

```lua
CFrame.Position: Vector3
```

The position of the CFrame as a [Vector3](https://create.roblox.com/docs/reference/engine/datatypes/Vector3).

### LookVector 

```lua
CFrame.LookVector: Vector3
```

The forward-pointing unit vector of the CFrame (the negative Z axis).

### RightVector 

```lua
CFrame.RightVector: Vector3
```

The right-pointing unit vector of the CFrame (the X axis).

### UpVector 

```lua
CFrame.UpVector: Vector3
```

The upward-pointing unit vector of the CFrame (the Y axis).

**Operations**

Matcha supports the following mathematical operations on `CFrame` types:

- **CFrame Multiplication**: `CFrame * CFrame` composition.
- **Vector Transformation**: `CFrame * Vector3` to transform a point into world space.
- **Equality**: `CFrame == CFrame` (uses reference equality).

**Methods**

### GetComponents 

```lua
function CFrame:GetComponents(): (number, number, number, number, number, number, number, number, number, number, number, number)
```

Returns the components of the CFrame: position `x`, `y`, `z` and the 9 rotation matrix components `r00`, `r01`, `r02`, `r10`, `r11`, `r12`, `r20`, `r21`, `r22`.

### Inverse 

```lua
function CFrame:Inverse(): CFrame
```

Returns the inverse of this CFrame.

### Lerp 

```lua
function CFrame:Lerp(target: CFrame, alpha: number): CFrame
```

Linearly interpolates between this CFrame and the target CFrame by alpha.

### PointToObjectSpace 

```lua
function CFrame:PointToObjectSpace(v: Vector3): Vector3
```

Transforms a Vector3 point from world space to the CFrame's local object space.

### PointToWorldSpace 

```lua
function CFrame:PointToWorldSpace(v: Vector3): Vector3
```

Transforms a Vector3 point from the CFrame's local object space to world space.

### ToEulerAnglesXYZ 

```lua
function CFrame:ToEulerAnglesXYZ(): (number, number, number)
```

Returns the Euler angles (in radians) of this CFrame using XYZ order.

### ToOrientation 

```lua
function CFrame:ToOrientation(): (number, number, number)
```

Returns the Euler angles (in radians) of this CFrame using YXZ order.

### VectorToObjectSpace 

```lua
function CFrame:VectorToObjectSpace(v: Vector3): Vector3
```

Transforms a Vector3 vector from world space to local object space.

### VectorToWorldSpace 

```lua
function CFrame:VectorToWorldSpace(v: Vector3): Vector3
```

Transforms a Vector3 vector from local object space to world space.

## Vector2 

[https://create.roblox.com/docs/reference/engine/datatypes/Vector2](https://create.roblox.com/docs/reference/engine/datatypes/Vector2)

The [Vector2](https://create.roblox.com/docs/reference/engine/datatypes/Vector2) data type represents a 2D value with direction and magnitude. Some applications include GUI elements and 2D mouse positions.

**Constructors**

### new 

```lua
Vector2.new(x : number, y : number)
```

Returns a [Vector2](https://create.roblox.com/docs/reference/engine/datatypes/Vector2) from the given x and y components.

**Properties**

### X 

```lua
Vector2.X: number
```

### Y 

```lua
Vector2.Y: number
```

## Color3 

The [Color3](https://create.roblox.com/docs/reference/engine/datatypes/Color3) data type describes a color using red, green, and blue components in the range of 0 to 1. Unlike the [BrickColor](https://create.roblox.com/docs/reference/engine/datatypes/BrickColor) data type which describes named colors, [Color3](https://create.roblox.com/docs/reference/engine/datatypes/Color3) is used for precise coloring of objects on screen through properties like [BasePart.Color](https://create.roblox.com/docs/reference/engine/classes/BasePart#Color).

**Constructors**

### new 

```lua
Color3.new(red: number, green: number, blue: number)
```

Returns a [Color3](https://create.roblox.com/docs/reference/engine/datatypes/Color3) with the given red, green, and blue values.

### fromRGB 

```lua
Color3.fromRGB(red: number, green: number, blue: number)
```

Returns a [Color3](https://create.roblox.com/docs/reference/engine/datatypes/Color3) from given components within the range of 0 to 255.

### fromHSV 

```lua
Color3.fromHSV(hue: number, saturation: number, value: number)
```

Returns a [Color3](https://create.roblox.com/docs/reference/engine/datatypes/Color3) from the given hue, saturation, and value components.

### fromHex 

```lua
Color3.fromHex(hex: string)
```

Returns a [Color3](https://create.roblox.com/docs/reference/engine/datatypes/Color3) from a given hex value.

**Properties**

### R 

```lua
Color3.R: number
```

### G 

```lua
Color3.G: number
```

### B 

```lua
Color3.B: number
```

---

## Category: Matcha VM
### Section: Drawing
Source URL: [https://doc.wabisabi.mom/matcha/drawing/](https://doc.wabisabi.mom/matcha/drawing/)

# Drawing 

The following snippet will display a red square on the user's screen for 5 seconds.

```lua
local square = Drawing.new("Square")
square.Filled = true
square.Color = Color3.fromRGB(255, 0, 0)
square.Position = Vector2.new(20, 20)
square.Size = Vector2.new(200, 200)
square.Visible = true
square.Corner = 20
wait(5)
square:Remove()
```

## Drawing.new 

```lua
Drawing.new(drawingType: string): DrawingObject
```

`drawingType` must be one of the following types:

- Square
- Line
- Circle
- Text
- Triangle
- Image

## DrawingObject 

**Methods**

### Remove 

```lua
function DrawingObject:Remove(): nil
```

**Base properties**

Shared set of properties across all `DrawingObject` types

### Color 

```lua
DrawingObject.Color: Color3
```

### Transparency 

```lua
DrawingObject.Transparency: number
```

### Visible 

```lua
DrawingObject.Visible: bool
```

### Position 

```lua
DrawingObject.Position: Vector2
```

### ZIndex 

```lua
DrawingObject.ZIndex: int
```

**Square properties**

### Size 

```lua
DrawingObject.Size: Vector2
```

### Filled 

```lua
DrawingObject.Filled: bool
```

**Line properties**

### From 

```lua
DrawingObject.From: Vector2
```

### To 

```lua
DrawingObject.To: Vector2
```

### Thickness 

```lua
DrawingObject.Thickness: int
```

**Circle properties**

### Radius 

```lua
DrawingObject.Radius: float
```

### NumSides 

```lua
DrawingObject.NumSides: int
```

### Thickness 

```lua
DrawingObject.Thickness: int
```

**Text properties**

### Text 

```lua
DrawingObject.Text: string
```

### Outline 

```lua
DrawingObject.Outline: bool
```

### Center 

```lua
DrawingObject.Center: bool
```

### Font 

```lua
DrawingObject.Font: Font
```

### FontSize 

```lua
DrawingObject.FontSize: int
```

**Triangle properties**

### PointA 

```lua
DrawingObject.PointA: Vector2
```

### PointB 

```lua
DrawingObject.PointB: Vector2
```

### PointC 

```lua
DrawingObject.PointC: Vector2
```

**Image properties**

### Data 

```lua
DrawingObject.Data: string
```

The raw binary string of the image data (e.g. loaded via `game:HttpGet`).

### Image Size 

```lua
DrawingObject.Size: Vector2
```

The width and height of the image (defaults to 50x50).

### Rounding 

```lua
DrawingObject.Rounding: number
```

The rounding radius of the image corners (defaults to 0).

## Fonts 

```lua
Drawing.Fonts.UI         -- ProggyClean
Drawing.Fonts.System     -- San Francisco
Drawing.Fonts.SystemBold -- SF Bold
Drawing.Fonts.Minecraft  -- Minecraft
Drawing.Fonts.Monospace  -- JetBrains
Drawing.Fonts.Pixel      -- Pixel
Drawing.Fonts.Fortnite   -- Fortnite
```

---

## Category: UI Library
### Section: Getting Started
Source URL: [https://doc.wabisabi.mom/ui-lib/](https://doc.wabisabi.mom/ui-lib/)

# Getting started 

Wabi Sabi is a UI library for Matcha, rendered with the Drawing API. It draws entirely with the Drawing API and polls input itself, so it does not depend on Roblox ScreenGuis or events.

## Installation 

```lua
loadstring(game:HttpGet("https://scripts.wabisabi.mom/wabi-sabi-ui-lib.lua"))()
local Library = WabiSabi
```

The library is accessed through the global `WabiSabi` rather than the return of the call.

## Quick start 

```lua
loadstring(game:HttpGet("https://scripts.wabisabi.mom/wabi-sabi-ui-lib.lua"))()
local Library = WabiSabi

local Window = Library:CreateWindow({
    Title = "My Menu",
    SubTitle = "v1.0",
    Size = Vector2.new(580, 460),
    Resize = true,
})

local Main = Window:AddTab({ Title = "Main", Icon = "house" })

Main:AddToggle({ Id = "auto_save", Title = "Auto save", Default = true, Callback = function(value)
    print("auto save", value)
end })

Main:AddSlider({ Id = "volume", Title = "Volume", Min = 0, Max = 100, Default = 50, Callback = function(value)
    print("volume", value)
end })

Library:Notify({ Title = "Loaded", Content = "Menu ready.", Duration = 4 })
```

---

## Category: UI Library
### Section: Window
Source URL: [https://doc.wabisabi.mom/ui-lib/window/](https://doc.wabisabi.mom/ui-lib/window/)

# Window 

```lua
local Window = Library:CreateWindow(config)
```

Only one window should be created per script.

## Configuration 

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `"Wabi"` | Title bar text. |
| `SubTitle` | string | `""` | Secondary title text. |
| `Size` | Vector2 | `580 x 460` | Initial window size. |
| `MinSize` | Vector2 | `470 x 380` | Minimum size while resizing. |
| `Resize` | boolean | `false` | Scales `Size` and `MinSize` to the viewport, relative to a 1920x1080 baseline. |
| `Theme` | string | `"Dark"` | Initial theme name. See [Theming](https://doc.wabisabi.mom/ui-lib/theme). |
| `Translucent` | boolean | `true` | `true` for subtle panel translucency, `false` for solid. |
| `MinimizeKey` | string | number | `"End"` | Key that toggles minimize. |
| `ConfigName` | string | `nil` | Default name used by `SaveConfig` / `LoadConfig`. |
| `AutoStep` | boolean | `true` | Starts the render loop automatically. |

## Methods 

| Method | Description |
| --- | --- |
| `Window:AddTab({ Title, Icon })` | Adds a tab and returns it. |
| `Window:SelectTab(index)` | Activates the tab at `index` (1-based). |
| `Window:Dialog(config)` | Opens a modal dialog. See [Dialogs](https://doc.wabisabi.mom/ui-lib/notifications). |
| `Window:BuildConfigSection(tab)` | Appends a prebuilt configuration manager. See [Configuration](https://doc.wabisabi.mom/ui-lib/config). |
| `Window:BuildInterfaceSection(tab)` | Appends a prebuilt theme, translucency, and minimize-key panel. |

The window can be dragged by its title bar, resized from the bottom-right corner, and minimized or maximized with the title bar buttons.

## Window control 

| Member | Description |
| --- | --- |
| `Library:Minimize()` | Toggles the minimized state. |
| `Library:Maximize(on?)` | Toggles or sets the maximized state. |
| `Library:Destroy()` | Unloads the interface and stops the render loop. |
| `Library:SafeCallback(fn, ...)` | Invokes a function with error isolation. |
| `Library.Unloaded` | `true` after `Destroy`; use it to terminate loops. |
| `Library.Loaded` | `true` while the interface is running. |
| `Library.Version` | Library version string. |

```lua
Tab:AddButton({ Title = "Unload", Callback = function() Library:Destroy() end })
```

---

## Category: UI Library
### Section: Tabs
Source URL: [https://doc.wabisabi.mom/ui-lib/tabs/](https://doc.wabisabi.mom/ui-lib/tabs/)

# Tabs and sections 

```lua
local Tab = Window:AddTab({ Title = "Controls", Icon = "sliders-horizontal" })
```

`Icon` is optional. It accepts a [Lucide](https://lucide.dev/icons) icon name (`"house"`) or a Phosphor icon in the form `"phosphor--"` (`"phosphor-users-bold"`). Icons are loaded asynchronously.

Sections group elements under a header:

```lua
local Audio = Tab:AddSection("Audio")
Audio:AddToggle({ ... })
Audio:AddSlider({ ... })

local Display = Tab:AddSection("Display")
Display:AddToggle({ ... })
```

`AddSection` returns a section object that owns its elements; add to the section, not the tab. Elements added directly to a tab before any section appear above the first header.

---

## Category: UI Library
### Section: Controls
Source URL: [https://doc.wabisabi.mom/ui-lib/controls/](https://doc.wabisabi.mom/ui-lib/controls/)

# Elements 
## Element basics 

Every element accepts these common keys:

| Key | Description |
| --- | --- |
| `Id` (or `Flag`) | Registers the element in `Library.Options` for save and load. |
| `Title` | Element label. |
| `Description` | Optional secondary line beneath the title. |
| `Icon` | Optional Lucide or Phosphor icon name. |

**Values.** Every element returns a handle. `handle.Value` reads the current value, and assigning `handle.Value = x` applies it. `handle:Get()` is equivalent to reading `.Value`, and `handle:SetValue(x)` sets it explicitly.

**Change notifications.** `Callback` runs on every change. `handle:OnChanged(fn)` registers a listener and additionally invokes it once with the current value.

**Error handling.** Callbacks are invoked through `Library:SafeCallback`. An error raised inside a callback is reported as a notification and does not interrupt the interface.

## Button 

```lua
Tab:AddButton({ Title = "Apply", Description = "Apply changes", Callback = function() end })
```

| Key | Type | Description |
| --- | --- | --- |
| `Callback` | `function()` | Runs when clicked. |

## Toggle 

```lua
local t = Tab:AddToggle({ Id = "auto_save", Title = "Auto save", Default = false, Keybind = "F1", Callback = function(value) end })
```

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Default` | boolean | `false` | Initial state. |
| `Keybind` | string | `nil` | Optional key that toggles the element, shown as an inline chip. |
| `Callback` | `function(value)` |  | Runs on change. |

Handle: `t.Value`, `t:Get()`, `t:SetValue(boolean)`, `t:OnChanged(fn)`, `t.keybind` (when a `Keybind` is set).

## Slider 

```lua
local s = Tab:AddSlider({ Id = "volume", Title = "Volume", Min = 0, Max = 100, Default = 50, Rounding = 0, Callback = function(value, oldValue) end })
```

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Min` | number | `0` | Minimum value. |
| `Max` | number | `100` | Maximum value. |
| `Default` | number | `Min` | Initial value. |
| `Rounding` | integer | `0` | Decimal places. |
| `Callback` | `function(value, oldValue)` |  | Runs on change. |

Handle: `s.Value`, `s:Get()`, `s:SetValue(number)`, `s:OnChanged(fn)`.

The displayed value is editable: click it to type a value directly.

## Dropdown 

```lua
local d = Tab:AddDropdown({ Id = "quality", Title = "Quality", Values = { "Low", "Medium", "High" }, Default = "Medium", Callback = function(value) end })
```

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Options` (or `Values`) | array | `{ "None" }` | Available choices. Any value type is accepted. |
| `Multi` | boolean | `false` | Enables multi-selection. |
| `Default` | value | index | array | first option | Initial selection. A number is treated as an index; an array sets multiple defaults. |
| `MaxItems` | integer | `6` | Visible rows before the list scrolls. |
| `Searchable` | boolean | `false` | Adds a search field to filter options. |
| `SearchPlaceholder` | string | `"Search..."` | Placeholder text for the search field. |
| `Displayer` | `function(value) -> string` | `tostring` | Customizes how each option is displayed. |
| `AllowNull` | boolean | `false` | Allows a single-selection dropdown to clear to `nil`. |
| `Callback` | `function(value)` |  | Runs on change. |

Handle: `d.Value`, `d:Get()`, `d:SetValue(value)`, `d:SetValues(list)`, `d:OnChanged(fn)`.

For single-selection, `Value` is the selected option. For multi-selection, `Value` is a set keyed by option:

```lua
for option in pairs(d.Value) do
    print(option)
end
```

## Keybind 

```lua
local k = Tab:AddKeybind({ Id = "ptt", Title = "Push to talk", Default = "V", Mode = "Hold", Callback = function(state) end })
```

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Default` | string | number | `nil` | Key name or virtual-key number. |
| `Mode` | string | `"Toggle"` | One of `"Always"`, `"Toggle"`, `"Hold"`. |
| `Callback` | `function(state)` |  | Runs when the bind is pressed. |
| `ChangedCallback` | `function(keyName)` |  | Runs when the bound key changes. |

Modes:

| Mode | Behavior |
| --- | --- |
| `Always` | `GetState()` always returns `true`. |
| `Toggle` | Each press flips a latched state; `Callback` receives the new state. |
| `Hold` | `GetState()` returns `true` while the key is held. |

Handle: `k.Value` (bound key name), `k:GetState()`, `k.mode`, `k.toggled`, `k:SetValue(key, mode)`, `k:OnClick(fn)`, `k:DoClick()`, `k:OnChanged(fn)`.

```lua
task.spawn(function()
    while not Library.Unloaded do
        if k:GetState() then
            -- key is held this frame
        end
        task.wait()
    end
end)
```

Accepted key names: `"A"`–`"Z"`, `"0"`–`"9"`, `"F1"`–`"F12"`, `"LeftControl"` / `"Ctrl"`, `"Shift"`, `"Alt"`, `"Space"`, `"End"`, the arrow keys, `"MB1"`, `"MB2"`, `"Mouse4"`, `"Mouse5"`. To rebind, click the field and press a key; `Esc` cancels and `Delete` clears the bind. Keybinds remain active while the interface is minimized.

## Colorpicker 

```lua
local c = Tab:AddColorpicker({ Id = "accent", Title = "Accent", Default = Color3.fromRGB(96, 205, 255), Transparency = 0, Callback = function(color) end })
```

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Default` | Color3 | white | Initial color. |
| `Transparency` | number | `nil` | Setting a value (0–1) enables an alpha channel. |
| `Callback` | `function(color)` |  | Runs on change. |

Handle: `c.Value` (Color3), `c:Get()`, `c.alpha` (0–1), `c:SetValue(color)`, `c:SetValueRGB(color, transparency)`, `c:OnChanged(fn)`.

The picker provides a saturation/value field, a hue bar, an optional alpha bar, hex and RGB fields, and Cancel/Done actions.

## Input 

```lua
local i = Tab:AddInput({ Id = "username", Title = "Username", Default = "", Placeholder = "type...", Callback = function(text) end })
```

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Default` | string | `""` | Initial text. |
| `Placeholder` | string | `""` | Placeholder shown when empty. |
| `Numeric` | boolean | `false` | Restricts input to numbers. |
| `Finished` | boolean | `false` | Runs `Callback` only when Enter is pressed. |
| `MaxLength` | integer | `nil` | Maximum character count. |
| `ClearOnFocusLost` | boolean | `false` | Clears the field after a `Finished` commit. |
| `Callback` | `function(text)` |  | Runs on change, or on Enter when `Finished`. |

Handle: `i.Value` (text), `i:Get()`, `i:SetValue(text)`, `i:OnChanged(fn)`.

## Paragraph 

```lua
local p = Tab:AddParagraph({ Title = "Notes", Content = "Line one.\nLine two.", TitleAlignment = "Left", ContentAlignment = "Left" })
```

| Key | Type | Description |
| --- | --- | --- |
| `Content` | string | Body text. Use `\n` for line breaks. |
| `TitleAlignment` | string | `"Left"`, `"Center"`, or `"Right"`. |
| `ContentAlignment` | string | `"Left"`, `"Center"`, or `"Right"`. |

Handle: `p.Value`, `p:Get()`, `p:SetContent(text)`, `p:SetValue(text)`, `p:OnChanged(fn)`.

---

## Category: UI Library
### Section: Reading Values
Source URL: [https://doc.wabisabi.mom/ui-lib/reading-values/](https://doc.wabisabi.mom/ui-lib/reading-values/)

# Reading values 

```lua
local saving = Library.Options.auto_save.Value
local volume = volumeSlider.Value
local quality = qualityDropdown:Get()
local username = usernameInput.Value
local held = keybind:GetState()
```

Values are read either by `Id` through `Library.Options`, or directly from a stored handle. For keybinds, `.Value` is the bound key name; use `:GetState()` to read whether it is active.

---

## Category: UI Library
### Section: Config
Source URL: [https://doc.wabisabi.mom/ui-lib/config/](https://doc.wabisabi.mom/ui-lib/config/)

# Configuration 

Elements with an `Id` are registered in `Library.Options` and included in saved configurations.

| Method | Description |
| --- | --- |
| `Library:SaveConfig(name)` | Writes the current values to `WabiSabi/.json`. |
| `Library:LoadConfig(name)` | Loads values from a saved configuration. |
| `Library:GetConfigs()` | Returns an array of saved configuration names. |
| `Library:SetAutoload(name)` | Marks a configuration to load on startup. |
| `Library:LoadAutoloadConfig()` | Loads the configuration marked for autoload. |

Saved value types: toggle, slider, input, dropdown, colorpicker, and keybind.

A complete manager UI is available without manual wiring:

```lua
local Settings = Window:AddTab({ Title = "Settings", Icon = "settings" })
Window:BuildInterfaceSection(Settings)
Window:BuildConfigSection(Settings)
Library:LoadAutoloadConfig()
```

To read individual values back out, see [Reading values](https://doc.wabisabi.mom/ui-lib/reading-values).

---

## Category: UI Library
### Section: Theme
Source URL: [https://doc.wabisabi.mom/ui-lib/theme/](https://doc.wabisabi.mom/ui-lib/theme/)

# Theming 

```lua
Library:SetTheme("Monokai")
Library:SetTranslucent(false)
```

`Library.Themes` is a sorted array of available theme names (55 total, including Dark, Light, Aqua, Monokai, Solarized, and GitHub). A theme selector can be built directly from it:

```lua
Tab:AddDropdown({ Title = "Theme", Options = Library.Themes, Default = "Dark", Callback = function(name)
    Library:SetTheme(name)
end })
```

Theme changes apply live. `Library:BuildInterfaceSection(tab)` provides a prebuilt theme and translucency panel.

---



## Category: UI Menu Binding (MatchaScripts)
### Section: Menu Binding API
Source URL: [https://github.com/cconstellation/MatchaScripts](https://github.com/cconstellation/MatchaScripts)

# Matcha â€” Menu Binding (Temporary)

Create custom menu tabs, widgets, and keybinds from Lua scripts.

```lua
UI.AddTab("My Script", function(tab)
    local sec = tab:Section("Settings", "Left")
    sec:Toggle("enabled", "Enabled")
    sec:Keybind("enabled_kb", 0x46, "hold")
    sec:SliderInt("range", "Range", 1, 5000, 2000)
end)
```

---

## UI

| | |
|---|---|
| `UI.AddTab(name, fn)` | Create a tab. `fn(tab)` runs every frame. |
| `UI.RemoveTab(name)` | Remove a tab. |
| `UI.GetValue(id)` | Read a widget value from anywhere. |
| `UI.SetValue(id, val)` | Write a widget value from anywhere. |

```lua
while true do
    if UI.GetValue("aim_on") then
        local fov = UI.GetValue("aim_fov")
    end
    wait()
end
```

---

## Sections

Created from the `tab` object. Two columns: `"Left"` and `"Right"`.
Optional pages turn a section into a tabbed card.

```lua
tab:Section(name, side)                            -> Section
tab:Section(name, side, {"Page 1", "Page 2"})      -> Section (tabbed)
tab:Section(name, side, pages, max_height)          -> Section (scrollable)
```

```lua
local sec = tab:Section("Aimbot", "Left", {"Main", "Advanced"}, 400)
if sec.page == 0 then
    -- Main page
elseif sec.page == 1 then
    -- Advanced page
end
```

Sections close automatically when a new one starts.

---

## Widgets

Every widget returns an **object** you can store and call methods on.

```lua
local toggle = sec:Toggle("aim_on", "Enabled")
toggle.value            -- current value
toggle:GetValue()       -- same, always fresh
toggle:SetValue(true)   -- change it
```

All widgets accept an **optional callback as the last argument**.

---

### Toggle

```lua
sec:Toggle(id, label [, default] [, callback]) -> Widget
```

```lua
sec:Toggle("aim_on", "Aimbot", function(state)
    print("Aimbot: " .. tostring(state))
end)

sec:Toggle("team_check", "Team Check", true)
```

---

### Keybind

Place after a Toggle. Left-click to rebind, right-click to pick mode.

```lua
sec:Keybind(id [, key [, type]]) -> KeybindWidget
```

| Arg | Description |
|---|---|
| `key` | VK code. `0` = unbound. |
| `type` | `"toggle"` `"hold"` `"always"` `"click"` |

```lua
sec:Toggle("aim_on", "Aimbot")
local kb = sec:Keybind("aim_kb", 0x46, "hold")  -- F, hold
-- local kb = sec:Keybind("aim_kb", Enum.KeyCode.F, "hold")  -- F, hold

kb:AddToHotkey("Aimbot", "aim_on")  -- show in hotkey list when aim_on is ON
```

**KeybindWidget methods:**

| | |
|---|---|
| `.value` / `:IsEnabled()` | Is the keybind active right now |
| `:GetKey()` | VK code / Enum.KeyCode |
| `:SetKey(vk)` | Rebind |
| `:GetKeyName()` | `"f"`, `"lmb"`, `"none"` |
| `:GetType()` | `"toggle"`, `"hold"`, `"always"`, `"click"` |
| `:SetType(str)` | Change mode |
| `:AddToHotkey(label, toggle_id)` | Show in hotkey overlay when toggle is ON |
| `:RemoveFromHotkey()` | Hide from overlay |

**VK codes:** `0x01` LMB Â· `0x02` RMB Â· `0x04` MMB Â· `0x05` X1 Â· `0x06` X2 Â· `0x41`â€“`0x5A` Aâ€“Z

**Enum keycodes:** `Enum.KeyCode.MouseButton1` LMB Â· `Enum.KeyCode.MouseButton2` RMB Â· `Enum.KeyCode.MouseButton3` MMB Â· `Enum.KeyCode.MouseButton4` X1 Â· `Enum.KeyCode.MouseButton5` X2 Â· `Enum.KeyCode.A`â€“`Enum.KeyCode.Z` Aâ€“Z

---

### SliderInt

```lua
sec:SliderInt(id, label, min, max [, default] [, callback]) -> Widget
```

```lua
sec:SliderInt("fov", "FOV Size", 10, 800, 180, function(val)
    print("FOV: " .. val)
end)
```

---

### SliderFloat

```lua
sec:SliderFloat(id, label, min, max [, default [, fmt]] [, callback]) -> Widget
```

```lua
sec:SliderFloat("smooth", "Smoothing", 0.1, 20.0, 6.0, "%.1f", function(val)
    print("Smooth: " .. val)
end)
```

---

### Combo

Returns a **ComboWidget** with item management. Callback gives `(index, text)`.

```lua
sec:Combo(id, label, items [, default] [, callback]) -> ComboWidget
```

```lua
local c = sec:Combo("hitbox", "Target", {"Head", "Torso", "Nearest"}, 0, function(idx, text)
    print("Target: " .. text)
end)

c:Add("Arms")              -- add option
c:Remove("Nearest")         -- remove option
c:Clear()                   -- remove all
c:GetItems()                -- {"Head", "Torso", "Arms"}
c:GetText()                 -- current selection string
c:SetValue(1)               -- select "Torso"
```

---

### Button

```lua
sec:Button(label [, callback])
sec:Button(label, width, height [, callback])
```

```lua
sec:Button("Reset All", function()
    UI.SetValue("aim_on", false)
    UI.SetValue("fov", 180)
end)
```

---

### ColorPicker

**Must follow a Toggle.** Callback gives `(Color3, alpha)`.

```lua
sec:ColorPicker(id [, r, g, b, a] [, callback]) -> Widget
```

```lua
sec:Toggle("box_on", "Box ESP")
sec:ColorPicker("box_col", 1, 0, 0, 1, function(color, alpha)
    print(color.R, color.G, color.B, alpha)
end)
```

---

### ColorPicker2

Dual picker. **Must follow a Toggle.** Callback gives `(Color3, a, Color3, a)`.

```lua
sec:ColorPicker2(id1, {r,g,b,a}, id2, {r,g,b,a} [, callback])
```

```lua
sec:Toggle("vis_check", "Visible Check")
sec:ColorPicker2("vis_col", {0,1,0,1}, "invis_col", {1,0,0,1}, function(c1, a1, c2, a2)
    print("Visible: " .. c1.R .. " Invisible: " .. c2.R)
end)
```

---

### InputText

Callback fires **when the field loses focus** (Enter / Escape / click away).

```lua
sec:InputText(id, label [, default] [, callback]) -> Widget
```

```lua
sec:InputText("webhook", "Webhook URL", "", function(text)
    print("Saved: " .. text)
end)
```

---

### Text Â· Tip Â· Spacing

```lua
sec:Text("Label text")
sec:Tip("Tooltip on the right side of previous widget")
sec:Spacing()
```

---

## Types

| Widget | Value type |
|---|---|
| Toggle | `bool` |
| SliderInt | `int` |
| SliderFloat | `float` |
| Combo | `int` (0-based) |
| InputText | `string` |
| ColorPicker | `r, g, b, a` |
| Keybind | `bool` |

---

## Callbacks

| Widget | Args | When |
|---|---|---|
| Toggle | `state` | Toggled |
| SliderInt | `value` | Dragging |
| SliderFloat | `value` | Dragging |
| Combo | `index, text` | Changed |
| Button | â€” | Clicked |
| ColorPicker | `Color3, alpha` | Changed |
| ColorPicker2 | `Color3, a, Color3, a` | Changed |
| InputText | `text` | Lost focus |

---

## Hotkey Overlay

Register a keybind to appear in the on-screen hotkey list.
It only shows when the linked toggle is **ON**.

```lua
sec:Toggle("esp_on", "ESP")
local kb = sec:Keybind("esp_kb", 0x02, "hold")
kb:AddToHotkey("ESP", "esp_on")

-- later:
kb:RemoveFromHotkey()
```

---

## Examples

### Aimbot + ESP

```lua
UI.AddTab("Script", function(tab)
    local aim = tab:Section("Aimbot", "Left", {"Targeting", "Silent"})

    if aim.page == 0 then
        aim:Toggle("aim_on", "Enabled")
        local kb = aim:Keybind("aim_kb", 0x02, "hold")
        kb:AddToHotkey("Aimbot", "aim_on")

        aim:Toggle("aim_tc", "Team Check", true)
        aim:Tip("Ignores teammates")
        aim:Combo("aim_bone", "Hitbox", {"Head", "Torso", "Nearest"}, 0)
        aim:SliderInt("aim_fov", "FOV", 10, 800, 180)
        aim:SliderFloat("aim_smooth", "Smoothing", 0.0, 20.0, 6.0, "%.1f")

    elseif aim.page == 1 then
        aim:Toggle("aim_silent", "Silent Aim")
        local skb = aim:Keybind("aim_skb", 0x04, "hold")
        skb:AddToHotkey("Silent Aim", "aim_silent")
        aim:SliderInt("aim_hc", "Hitchance", 1, 100, 85)
    end

    local gun = tab:Section("Weapon", "Left")
    gun:Toggle("gun_norecoil", "No Recoil")
    gun:Toggle("gun_nospread", "No Spread")
    gun:Toggle("gun_infammo", "Infinite Ammo")

    local esp = tab:Section("ESP", "Right")
    esp:Toggle("esp_on", "Enabled")
    local ekb = esp:Keybind("esp_kb")
    ekb:AddToHotkey("ESP", "esp_on")

    esp:Toggle("esp_box", "Box")
    esp:ColorPicker("esp_boxcol", 1, 0, 0, 1)
    esp:Toggle("esp_vis", "Visible Check")
    esp:ColorPicker2("vis_col", {0,1,0,1}, "invis_col", {1,0,0,1})
    esp:Toggle("esp_name", "Name")
    esp:Toggle("esp_hp", "Health Bar")
    esp:SliderInt("esp_dist", "Distance", 100, 20000, 8000)

    local misc = tab:Section("Misc", "Right")
    misc:InputText("webhook", "Webhook", "", function(text)
        print("Webhook: " .. text)
    end)
    misc:Button("Reset", function()
        UI.SetValue("aim_on", false)
        UI.SetValue("aim_smooth", 6.0)
        UI.SetValue("esp_on", false)
        UI.SetValue("esp_dist", 8000)
    end)
end)
```

### Widget Objects

```lua
UI.AddTab("Demo", function(tab)
    local sec = tab:Section("Objects", "Left")

    local t = sec:Toggle("demo_t", "Toggle")
	local k = sec:Keybind("demo_k", 0x46, "toggle")
    local s = sec:SliderInt("demo_s", "Slider", 0, 100, 50)
    local c = sec:Combo("demo_c", "Combo", {"A", "B", "C"})
    local i = sec:InputText("demo_i", "Input", "hello")

    local actions = tab:Section("Actions", "Right")

    actions:Button("Read All", function()
        print("toggle: " .. tostring(t.value))
        print("slider: " .. s:GetValue())
        print("combo: " .. c:GetText() .. " [" .. c.value .. "]")
        print("input: " .. i.value)
        print("key: " .. k:GetKeyName() .. " [" .. k:GetType() .. "]")
        print("active: " .. tostring(k:IsEnabled()))
    end)

    actions:Button("Write All", function()
        t:SetValue(true)
        s:SetValue(75)
        c:SetValue(2)
        i:SetValue("world")
        k:SetKey(0x47)
        k:SetType("hold")
    end)

    actions:Button("Combo Items", function()
        c:Add("D")
        c:Remove("A")
        local items = c:GetItems()
        for idx, name in ipairs(items) do
            print(idx .. ": " .. name)
        end
    end)
end)
```



---

# Part 2: Matcha LuaVM — Advanced Knowledge Base, Memory Offsets, and Safe Coding Patterns (Compiled from latte-doc)

# Matcha LuaVM — Knowledge Base
> Compiled from session notes and tested scripts. Reflects all updates through latest test suites.

---

---

## What is Matcha

Matcha is an external executor/cheat tool for Roblox that emulates an internal executor through a VM layer. It runs Lua scripts externally but provides access to game internals like memory reading, input simulation, and drawing. It has its own UI framework for building tabs and menus that attach to Matcha's interface.

---

---

## Lua Standard Library Coverage

### Unsupported Syntax

- `goto` keyword — causes "Incomplete statement: expected assignment or a function call". Use `if/else` instead.
- Bitwise operators (`&`, `|`, `~`, `<<`, `>>`) — syntax error. Use `bit32` library.
- Floor division (`//`) — syntax error. Use `math.floor(a/b)`.
- Decimal literals like `14.4` in some positions — "Malformed number". Use `144/10` workaround.
- Scientific notation (`1e10`) in some contexts — "Malformed number". Use plain integers.

---

### pcall / error — Critical Behaviour

`error()` called explicitly does **not** get caught by `pcall`. It prints bare to the console and pcall returns `true` with a nil error object. Only VM-level errors are catchable.

```lua
-- VM errors ARE caught correctly
local ok, err = pcall(function() local x = nil; return x.y end)
-- ok = false, err = "Matcha:N: attempt to index nil with 'y'"

-- Explicit error() is NOT caught
local ok, err = pcall(function() error("something went wrong") end)
-- ok = true, err = nil  (wrong! message prints to console instead)

-- WORKAROUND: use a return-value pattern instead
local function safeOp()
    if somethingBad then return nil, "something went wrong" end
    return result
end
local val, err = safeOp()
if not val then -- handle err end
```

`xpcall` is similarly broken — the message handler never fires and return value is always nil.

`assert()` **does** work correctly — it is caught by pcall and returns a proper error string:

```lua
-- assert() IS caught by pcall
local ok, err = pcall(function() assert(false, "msg") end)
-- ok = false, err = "Matcha:N: msg"

-- Use assert for validation instead of error():
local function requireInstance(v)
    assert(typeof(v) == "Instance", "expected Instance, got " .. typeof(v))
    return v
end
```

### loadstring — Correct Behaviour

`loadstring` returns a function that executes, but `return` statements inside the chunk are silently dropped. Syntax errors do not return `nil, err` — they return a function that errors when called.

```lua
-- WRONG — return value is always nil
local f = loadstring("return 42")
local val = f()  -- nil

-- CORRECT — use _G as a side channel
_G.__result = nil
local f = loadstring("_G.__result = 42")
f()
local val = _G.__result  -- 42
_G.__result = nil  -- clean up

-- ALSO CORRECT — define a function in the chunk
_G.__fn = nil
local f = loadstring("_G.__fn = function(x) return x * 2 end")
f()
local result = _G.__fn(21)  -- 42
_G.__fn = nil
```

`setfenv` on a loadstring chunk **crashes** — use the `_G` write pattern instead.

---

## CFrame

CFrame is now a table global with several constructors working. **Not fully implemented** — several constructors crash.

### What Works

```lua
-- Constructors
CFrame.new()                                              -- identity CFrame
CFrame.new(x, y, z)                                       -- translation only
CFrame.new(x,y,z, r00,r01,r02, r10,r11,r12, r20,r21,r22) -- full 12-component form
CFrame.Angles(rx, ry, rz)                                 -- rotation only
CFrame.lookAt(position, target)                           -- look-at

-- Properties
cf.X, cf.Y, cf.Z          -- position components
cf.Position               -- Vector3
cf.LookVector             -- Vector3
cf.UpVector               -- Vector3
cf.RightVector            -- Vector3

-- Methods
cf:Lerp(cf2, t)           -- returns CFrame
cf:Inverse()              -- returns CFrame
cf:ToEulerAnglesXYZ()     -- returns rx, ry, rz
cf:GetComponents()        -- returns 12 numbers
cf:PointToWorldSpace(v3)  -- returns Vector3
cf:PointToObjectSpace(v3) -- returns Vector3
cf:VectorToWorldSpace(v3) -- returns Vector3

-- Arithmetic
cf * cf2    -- CFrame
cf * v3     -- Vector3

-- Instance property
hrp.CFrame              -- now returns CFrame (was nil before)
hrp.CFrame = newCFrame  -- write works
```

### What Does NOT Work

```lua
CFrame.new(position, lookAtPosition)   -- CRASHES (2 Vector3 args)
CFrame.fromEulerAnglesXYZ(rx, ry, rz)  -- nil / crashes
CFrame.fromEulerAnglesYXZ(rx, ry, rz)  -- nil / crashes
CFrame.fromMatrix(pos, vX, vY, vZ)     -- nil / crashes
CFrame.identity                        -- nil
cf:ToEulerAnglesYXZ()                  -- CRASHES
cf:ToObjectSpace(cf2)                  -- CRASHES
cf:ToWorldSpace(cf2)                   -- CRASHES
```

### 12-Component Form Replaces fromMatrix

`CFrame.new(x,y,z, r00…r22)` takes position then a row-major 3×3 rotation matrix. The third row is the **back** vector (negative LookVector).

```lua
-- CFrame.fromMatrix(pos, vRight, vUp, vBack) equivalent:
local cf = CFrame.new(
    pos.X, pos.Y, pos.Z,
    vRight.X, vRight.Y, vRight.Z,
    vUp.X,    vUp.Y,    vUp.Z,
    vBack.X,  vBack.Y,  vBack.Z   -- vBack = -LookVector
)

-- Identity CFrame at position:
local cf = CFrame.new(x, y, z,  1,0,0,  0,1,0,  0,0,1)
```

### fromEulerAnglesYXZ Workaround

```lua
-- Pure yaw rotation
local cf = CFrame.Angles(0, yawRadians, 0)

-- Full rotation with specific axis order — chain multiplications
local cf = CFrame.Angles(rx, 0, 0) * CFrame.Angles(0, ry, 0) * CFrame.Angles(0, 0, rz)
```

### Common Patterns

```lua
-- Rotate player to face a yaw angle
local rx, ry, rz = hrp.CFrame:ToEulerAnglesXYZ()
hrp.CFrame = CFrame.new(hrp.CFrame.X, hrp.CFrame.Y, hrp.CFrame.Z)
           * CFrame.Angles(0, newYaw, 0)
-- NOTE: CFrame.new(x,y,z) without rotation resets rotation to identity.
-- Always multiply by a rotation component.

-- Look at a target
hrp.CFrame = CFrame.lookAt(hrp.Position, targetPosition)

-- Offset 5 units in front
local frontCF = hrp.CFrame * CFrame.new(0, 0, -5)

-- Shift position while preserving rotation
hrp.CFrame = hrp.CFrame + Vector3.new(0, 5, 0)

-- Extract yaw
local _, ry, _ = hrp.CFrame:ToEulerAnglesXYZ()
local yawDegrees = math.deg(ry)
```

### Memory-Based CFrame Rotation (legacy workaround — still needed for fromMatrix / fromEulerAnglesYXZ)

The only way to set an exact rotation matrix without recomputing Euler angles, or for any crashed constructor:

```lua
-- Fetch offsets from external JSON (game-version-specific)
local HttpService = game:GetService("HttpService")
local response = game:HttpGet("https://offsets.ntgetwritewatch.workers.dev/offsets.json")
local offsets = HttpService:JSONDecode(response)

local hrp = game.Players.LocalPlayer.Character.HumanoidRootPart
local primitive = memory_read("uintptr", hrp.Address + offsets.Primitive)

-- Convert yaw degrees to rotation matrix components
local yawDegrees = 90
local yaw = yawDegrees * math.pi / 180
local fx = math.cos(yaw)
local fz = math.sin(yaw)

local r00=-fz  local r01=0  local r02=-fx
local r10=0    local r11=1  local r12=0
local r20=fx   local r21=0  local r22=-fz

local cf  = offsets.CFrame
local vel = offsets.Velocity

local px = memory_read("float", primitive + offsets.Position)
local py = memory_read("float", primitive + offsets.Position + 0x4)
local pz = memory_read("float", primitive + offsets.Position + 0x8)

for i = 1, 10000 do
    memory_write("float", primitive + cf + 0x00, r00)
    memory_write("float", primitive + cf + 0x04, r01)
    memory_write("float", primitive + cf + 0x08, r02)
    memory_write("float", primitive + cf + 0x0C, r10)
    memory_write("float", primitive + cf + 0x10, r11)
    memory_write("float", primitive + cf + 0x14, r12)
    memory_write("float", primitive + cf + 0x18, r20)
    memory_write("float", primitive + cf + 0x1C, r21)
    memory_write("float", primitive + cf + 0x20, r22)
    memory_write("float", primitive + cf + 0x24, px)
    memory_write("float", primitive + cf + 0x28, py)
    memory_write("float", primitive + cf + 0x2C, pz)
    memory_write("float", primitive + vel + 0x0, 0)
    memory_write("float", primitive + vel + 0x4, 0)
    memory_write("float", primitive + vel + 0x8, 0)
end
```

### Reading LookVector from Memory (Killer Tracer / Remote Players)

Since `cam.CFrame` methods fail and CFrame.new(pos, lookAt) crashes, read the look vector directly:

```lua
-- Primitive pointer offset from HumanoidRootPart: 0x148
-- Rotation matrix floats (column-major): r02, r12, r22 = third column = look/back vector
local primPtr = memory_read("uintptr_t", hrp.Address + 0x148)
if type(primPtr) == "number" and primPtr > 0x100000 then
    local r02 = memory_read("float", primPtr + 0xC8)
    local r12 = memory_read("float", primPtr + 0xD4)
    local r22 = memory_read("float", primPtr + 0xE0)
    local lookVec = Vector3.new(-r02, -r12, -r22)  -- negate = forward
end
```

| Component | Offset |
|-----------|--------|
| r02 (look X) | `primPtr + 0xC8` |
| r12 (look Y) | `primPtr + 0xD4` |
| r22 (look Z) | `primPtr + 0xE0` |

### CFrame Equality Is Reference-Based

```lua
CFrame.new(1,2,3) == CFrame.new(1,2,3)  -- false (different objects)
local cf = CFrame.new(1,2,3)
cf == cf  -- true (same reference)
```

For value comparison use `GetComponents` or compare individual fields:

```lua
local function cfEqual(a, b, eps)
    eps = eps or 0.0001
    return math.abs(a.X - b.X) < eps
       and math.abs(a.Y - b.Y) < eps
       and math.abs(a.Z - b.Z) < eps
       and math.abs(a.LookVector.X - b.LookVector.X) < eps
       and math.abs(a.LookVector.Z - b.LookVector.Z) < eps
end
```

---

## Vector3

Full support as of the latest update. All methods now work.

### Full Working API

```lua
-- Construction
Vector3.new(x, y, z)  -- works
Vector3.new()         -- zero vector (0, 0, 0)
Vector3.zero          -- (0,0,0)
Vector3.one           -- (1,1,1)

-- Arithmetic
v + v2    v - v2    v * scalar    v / scalar    v * v2  -- component-wise
-v        -- unary negation (now works)
v == v2   v ~= v2

-- Properties
v.X, v.Y, v.Z   -- components
v.Magnitude      -- number
v.Unit           -- Vector3 (normalized) — .X etc. accessible

-- Methods
v:Dot(v2)             -- number
v:Cross(v2)           -- Vector3
v:Lerp(v2, t)         -- Vector3
v:Max(v2)             -- Vector3 (component-wise max)
v:Min(v2)             -- Vector3 (component-wise min)
v:Abs()               -- Vector3 — NOTE: method call, NOT property
v:Floor()             -- Vector3
v:Ceil()              -- Vector3
v:FuzzyEq(v2, eps)    -- bool
```

> **Warning:** `v.Abs` as a property **crashes** — always use `v:Abs()`.

```lua
tostring(Vector3.new(1, 2, 3))
-- "Vector3(1.0000, 2.0000, 3.0000)"
```

### Manual Math (no longer needed, kept for reference)

```lua
-- Manual dot product (use v:Dot now)
local dot = a.X*b.X + a.Y*b.Y + a.Z*b.Z

-- Manual normalize (use v.Unit now)
local mag = math.sqrt(v.X*v.X + v.Y*v.Y + v.Z*v.Z)
local ux, uy, uz = v.X/mag, v.Y/mag, v.Z/mag
```

---

## Vector2

Same implementation level as Vector3. All basic operations work; method availability matches.

### Working
```lua
Vector2.new(x, y)           -- works
v.X, v.Y                    -- works
v.Magnitude                 -- works
v.Unit                      -- property read works, but .X on result CRASHES
v + v2, v * scalar, v == v  -- works
Vector2.zero, Vector2.one   -- exist
```

### Broken
```lua
v:Dot(v2)    -- fails
v:Cross(v2)  -- fails
v:Lerp(v2, t) -- fails
```

Use manual math for these on Vector2.

---

## Color3

### Working
```lua
Color3.new(r, g, b)        -- 0-1 range
Color3.fromRGB(r, g, b)    -- 0-255 range
Color3.fromHSV(h, s, v)    -- works
Color3.fromHex("#RRGGBB")  -- works
c.R, c.G, c.B              -- component reads work
```

### Broken
```lua
c:Lerp(c2, t)  -- fails
c:ToHSV()      -- fails
c:ToHex()      -- fails
```

### Color3 Gotcha

`Color3.new()` takes 0–1 values. `Color3.fromRGB()` takes 0–255. `BrickColor.Color` returns 0–1 already — do **not** multiply by 255.

```lua
Color3.new(1, 1, 1)           -- white, correct
Color3.new(255, 255, 255)     -- WRONG
Color3.fromRGB(255, 255, 255) -- white, correct
torso.BrickColor.Color        -- already 0-1, use directly
```

### Manual Color Lerp

```lua
local function lerpColor(c1, c2, t)
    return Color3.fromRGB(
        math.floor(c1.R*255 + (c2.R*255 - c1.R*255) * t),
        math.floor(c1.G*255 + (c2.G*255 - c1.G*255) * t),
        math.floor(c1.B*255 + (c2.B*255 - c1.B*255) * t)
    )
end
```

---

## Memory Reading & Writing

Matcha exposes `memory_read` and `memory_write` in unsafe mode.

### Type Support

```lua
memory_read("byte",      addr)   -- ✓ single byte
memory_read("float",     addr)   -- ✓ float32
memory_read("double",    addr)   -- ✓ float64
memory_read("int",       addr)   -- ✓
memory_read("uint",      addr)   -- ✓
memory_read("int32",     addr)   -- ✓
memory_read("uint32",    addr)   -- ✓
memory_read("int64",     addr)   -- ✓
memory_read("uint64",    addr)   -- ✓
memory_read("uintptr",   addr)   -- ✓ pointer / address
memory_read("uintptr_t", addr)   -- ✓ identical to uintptr
memory_read("string",    addr)   -- ✓ string pointer
memory_read("bool",      addr)   -- ✗ FAILS

memory_write("float", addr, value)  -- write (same type strings apply)
```

### Safety

```lua
-- Always pcall memory reads — they can throw on bad addresses
local ok, val = pcall(memory_read, "float", addr)
if ok and val then ... end

-- Address guard — skip obviously invalid pointers
if not addr or addr <= 4096 then return nil end
```

> **Note:** Reads at addresses 0, 1, and 4096 do **not** throw — they succeed (returning garbage values). The `addr <= 4096` guard is a safety convention, not enforced by the API. Keep it in your code regardless.

> **Note:** Writing to an invalid address fails silently without crashing Matcha.

`getbase()` — confirmed working, returns the Roblox base address as a non-zero number.

### Confirmed Working Offsets (version-6776addb8fbc4d17)

```lua
local VISIBLE_OFFSET = 1461   -- GuiObject.Visible (byte)
local SOUNDID_OFFSET = 224    -- Sound.SoundId (string ptr)
local VALUE_OFFSET   = 208    -- Misc.Value (float)

local INST = {
    ClassDescriptor = 24,
    ClassName       = 8,
    Name            = 176,
    ChildrenStart   = 120,   -- was 112 in older versions
    ChildNode       = 8,
}


local HUM = {
    Health       = 404,
    MaxHealth    = 436,  -- also readable at 408 (exact purpose of duplicate unclear)
    JumpHeight   = 428,  -- 7.2 default
    JumpPower    = 432,  -- 50.0 default
    AutoRotate   = 420,  -- 1.0 = enabled, 0.0 = disabled (float)
    WalkSpeed    = 468,  -- 16.0 default  ⚠ DANGEROUS if moving — see physics validation section
}

local CAM = {
    ViewportSize = 744,
}

local GUI = {
    AbsolutePosition = 272,
    AbsoluteSize     = 280,
}
```

### Humanoid Health via Memory

More reliable for remote players than the Instance API:

```lua
local function getHealthFromAddr(humanoid)
    local addr = tonumber(humanoid.Address)
    if not addr or addr <= 4096 then
        return humanoid.Health, humanoid.MaxHealth
    end
    local okH, health    = pcall(memory_read, "float", addr + HUM.Health)
    local okM, maxHealth = pcall(memory_read, "float", addr + HUM.MaxHealth)
    if okH and okM and health and maxHealth then
        return health, maxHealth
    end
    return humanoid.Health, humanoid.MaxHealth
end
```

### GUI Visibility via Memory

```lua
local function isGuiVisible(guiObject)
    local addr = tonumber(guiObject.Address)
    if not addr or addr <= 4096 then return false end
    local ok, byte = pcall(memory_read, "byte", addr + VISIBLE_OFFSET)
    return ok and byte ~= 0
end
```

### Sound ID Reading via Memory

```lua
local function readSoundId(soundObject)
    local addr = tonumber(soundObject.Address)
    if not addr or addr <= 4096 then return nil end
    local strPtr = readPtr(addr + SOUNDID_OFFSET)
    if not strPtr then return nil end
    local s = readStr(strPtr)
    if not s then return nil end
    return s:match("%d+")  -- extract numeric ID
end
```

---

## Task Library

```lua
task.spawn   -- ✓
task.wait    -- ✓ (timing accurate: 0.05s wait ≈ 0.0504s actual)
task.delay   -- ✓
task.defer   -- ✓
task.cancel  -- ✗ nil, does not exist

spawn        -- ✓ (legacy)
wait         -- ✓ (legacy)
delay        -- ✗ nil (legacy; use task.delay instead)
```

Since `task.cancel` doesn't exist, use a flag to cancel delayed calls:

```lua
local cancelled = false
task.delay(5, function()
    if cancelled then return end
    -- do thing
end)
-- later:
cancelled = true
```

Matcha uses `_COROUTINES` to track coroutines created via `task.spawn`. Entries are **not removed when coroutines finish** — it accumulates over time.

---

## Loop Patterns

### task.spawn + task.wait (polling, non-frame-synced)

```lua
local running = true
task.spawn(function()
    while running do
        task.wait(0.05)  -- 20hz
        -- your code
    end
end)

-- Stop it
running = false
```

### RunService (frame-synced — preferred)

```lua
local RS = game:GetService("RunService")

-- Heartbeat (~10Hz, physics rate)
local conn = RS.Heartbeat:Connect(function(dt)
    -- dt = elapsed time since last heartbeat (~0.1s)
end)

-- RenderStepped (~63Hz, render rate)
local conn = RS.RenderStepped:Connect(function(dt)
    -- dt = number
end)

-- To stop:
conn:Disconnect()  -- from OUTSIDE the callback only
```

> `task.wait()` with no argument = one frame (~0.016s at 60fps).
> `os.clock()` for timing.
> No `goto` keyword — use nested ifs instead.
> No `Enum.HumanoidStateType` — enums not available.

---

## RunService

All three events connect, disconnect, and fire. Confirmed rates over 300ms:

| Event | Count / 300ms | dt param |
|---|---|---|
| `Heartbeat` | ~3 | `number` (~0.097s) |
| `RenderStepped` | ~19 | `number` |
| `Stepped` | ~3 | first = elapsed time `number`, second = **nil** |

### ⚠ Disconnect From Inside Callback CRASHES

```lua
-- BROKEN — conn is nil inside the callback at capture time
local conn
conn = RS.Heartbeat:Connect(function()
    conn:Disconnect()  -- CRASHES
end)

-- CORRECT — use a flag instead
local running = true
local conn = RS.Heartbeat:Connect(function(dt)
    if not running then return end
    -- your code
end)
-- To stop: running = false  (or conn:Disconnect() from outside)
```

### RunService Methods — All Crash

```lua
RS:IsClient()   -- CRASHES
RS:IsServer()   -- CRASHES
RS:IsRunMode()  -- CRASHES
RS:IsStudio()   -- CRASHES
```

Only use the signal events (`Heartbeat`, `RenderStepped`, `Stepped`). Never call RunService methods.

---

## Input System

### VK Codes (Windows Virtual Key codes)

```lua
-- Mouse
0x01  -- LMB
0x02  -- RMB
0x04  -- MMB

-- Letters (0x41-0x5A = A-Z)
0x41=A  0x42=B  0x43=C  0x44=D  0x45=E
0x46=F  0x47=G  0x48=H  0x49=I  0x4A=J
0x4B=K  0x4C=L  0x4D=M  0x4E=N  0x4F=O
0x50=P  0x51=Q  0x52=R  0x53=S  0x54=T
0x55=U  0x56=V  0x57=W  0x58=X  0x59=Y  0x5A=Z

-- Numbers (0x30-0x39 = 0-9)
0x30=0  0x31=1  0x32=2  0x33=3  0x34=4
0x35=5  0x36=6  0x37=7  0x38=8  0x39=9

-- Special
0x20  -- Space
0x0D  -- Enter

-- Function keys
0x70=F1  0x71=F2  0x72=F3  0x73=F4
```

### Input Functions

```lua
iskeypressed(vk)    -- returns bool (VK code)
keypress(vk)
keyrelease(vk)
mouse1press()
mouse1release()
mouse1click()
ismouse1pressed()
mouse2press()
mouse2release()
mouse2click()
ismouse2pressed()
mousemoverel(0, dx, dy)     -- requires leading 0 — crashes without it
mousemoveabs(0, x, y)       -- requires leading 0 — crashes without it
mousescroll(0, delta)       -- requires leading 0; positive = up, negative = down
```

> `mousemoveabs` and `mousemoverel` have **immediate visible effect** — the cursor moves on screen instantly.

### iskeypressed vs UIS:IsKeyDown

These use **different** key code systems:

```lua
-- iskeypressed uses Windows VK codes
iskeypressed(0x41)   -- A key (VK = 65)
iskeypressed(0x20)   -- Space (VK = 32)

-- UIS:IsKeyDown uses Roblox Enum.KeyCode values (which are just numbers)
UIS:IsKeyDown(Enum.KeyCode.A)      -- A key (Enum value = 1)
UIS:IsKeyDown(Enum.KeyCode.Space)  -- Space (Enum value = 31)
```

`Enum.KeyCode.A` returns a **number**, not an Enum object — no `.Name` or `.Value` properties. Full table: A–Z (1–26), Space (31), Enter (32), Escape (33), MouseButton1 (34), MouseButton2 (35), LeftShift (27), RightShift (28), LeftControl (29), RightControl (30).

### UIS Availability

```lua
UIS.InputBegan:Connect(fn)    -- ✓
UIS:IsKeyDown(Enum.KeyCode.A) -- ✓
Enum.KeyCode                  -- ✓ (table of numbers)
UIS:GetKeysPressed()          -- ✗ fails
UIS:GetMouseLocation()        -- ✗ fails
```

> **Note:** `UserInputService` is a **table**, not userdata — it's a partial shim. `input.KeyCode` in `InputBegan` returns raw VK integer.

---

## Drawing API

### Types

All four non-Text types work completely.

```lua
local line = Drawing.new("Line")
line.Thickness = 1
line.Color = Color3.fromRGB(255, 0, 0)
line.Visible = true
line.From = Vector2.new(0, 0)
line.To = Vector2.new(100, 100)

local circle = Drawing.new("Circle")
circle.Position = Vector2.new(x, y)
circle.Radius   = 10
circle.Filled   = false
circle.Color    = Color3.fromRGB(255, 255, 255)
circle.Visible  = true

local square = Drawing.new("Square")
square.Position = Vector2.new(x, y)
square.Size     = Vector2.new(w, h)
square.Filled   = false
square.Visible  = true

local tri = Drawing.new("Triangle")
tri.PointA = Vector2.new(x1, y1)
tri.PointB = Vector2.new(x2, y2)
tri.PointC = Vector2.new(x3, y3)
tri.Filled = false
tri.Visible = true

local text = Drawing.new("Text")
text.Font     = Drawing.Fonts.System  -- UI, System, SystemBold, Minecraft, Monospace, Pixel, Fortnite
text.Size     = 16
text.Text     = "hello"
text.Color    = Color3.fromRGB(255, 255, 255)
text.Outline  = true
text.Center   = true
text.Visible  = true
text.Position = Vector2.new(100, 100)
```

### Drawing.Text — Confirmed Quirks

- **`.Color` read always returns nil** — write works visually but reading the property back always returns nil. Same for all color properties on Text.
- **`.OutlineColor` write FAILS** — do not set it.
- **`.Center = true` works correctly for single-line text** — centers both horizontally and vertically around the position point.
- **`.Center = true` breaks with `\n` multiline text** — horizontal centering is miscalculated, lines appear slightly off-center. More lines = more shift. Newline characters are likely included in the width calculation.
- **Workaround for multiline** — use `Center = false` and calculate X manually, or use one Drawing.Text per line.

```lua
-- BROKEN — multiline + Center=true drifts sideways
text.Center = true
text.Text   = "line 1\nline 2\nline 3"

-- CORRECT — one object per line
local lines = {"line 1", "line 2", "line 3"}
for i, line in ipairs(lines) do
    local t = Drawing.new("Text")
    t.Font = Drawing.Fonts.System; t.Size = 16
    t.Color = Color3.fromRGB(255,255,255)
    t.Center = true
    t.Position = Vector2.new(cx, cy + (i-1) * 20)
    t.Text = line; t.Visible = true
end

-- Remove a drawing
drawing:Remove()
```

### WorldToScreen

```lua
-- Converts 3D world position to 2D screen position
local screenPos, onScreen = WorldToScreen(worldPos)
-- screenPos = Vector2, onScreen = bool
-- Always pcall — can throw if camera not ready
local ok, screenPos, onScreen = pcall(WorldToScreen, position)
```

### Drawing.Image

`Drawing.new("Image")` creates successfully. Base properties work (`Visible`, `Position`, `Size`, `Transparency`, `ZIndex`, `Color`, `Rounding`). Setting the image uses the `Data` property:

```lua
local img = Drawing.new("Image")
img.Position = Vector2.new(100, 100)
img.Size     = Vector2.new(200, 200)

-- Fetch image bytes and write directly
local bytes = game:HttpGet("https://example.com/image.png")
img.Data    = bytes
img.Visible = true
-- Silently fails with console message "Drawing.Image: failed to load image data" if bytes are invalid
```

Broken properties:
```lua
img.Image    -- CRASHES
img.Texture  -- CRASHES
img.Uri      -- CRASHES
img.Url      -- CRASHES
img.FlipX    -- nil
img.FlipY    -- nil
img.Rotation -- CRASHES on write
```

### ZIndex Layering Convention

| Layer | ZIndex | Content |
|-------|--------|---------|
| Card background | 50 | Filled squares/circles |
| Card border | 51 | Border lines |
| Content | 52 | Text, buttons |
| Button labels | 54 | On top of button fills |

---

## HTTP

### Working

```lua
game:HttpGet(url)                        -- ✓
game:HttpGet(url, headersTable)          -- ✓ headers are forwarded
game:HttpPost(url, body)                 -- ✓
game:HttpPost(url, body, contentType)    -- ✓
game:HttpPost(url, body, contentType, headersTable)  -- ✓

-- Examples
game:HttpGet(url, {
    ["X-Custom-Header"] = "value",
    ["Authorization"]   = "Bearer token",
    ["Accept"]          = "application/json"
})

game:HttpPost(
    "https://api.example.com/data",
    HttpService:JSONEncode({ key = "value" }),
    "application/json",
    { ["Authorization"] = "Bearer token" }
)

-- Lowercase global aliases
httpget(url)          -- identical to game:HttpGet
httppost(url, ...)    -- identical to game:HttpPost

HttpService:JSONEncode(t)
HttpService:JSONDecode(str)
HttpService:GenerateGUID(includeDashes)  -- returns 36-char string
```

### Not Available

```lua
HttpService:RequestAsync({...})  -- fails
```

---

## Services

| Service | Status |
|---------|--------|
| Players | ✓ userdata |
| Workspace | ✓ userdata |
| UserInputService | ✓ **table** (not userdata — partial shim) |
| HttpService | ✓ userdata |
| RunService | ✓ userdata |
| TweenService | ✓ userdata (but `TweenInfo.new` is nil — unusable) |
| ReplicatedStorage | ✓ userdata |
| MarketplaceService | ✓ userdata |
| BadgeService | ✓ userdata |
| Stats | ✓ userdata |
| DataStoreService | ✗ nil |
| VirtualInputManager | ✗ nil |

`RunService:IsClient()` and `IsServer()` both **crash** — do not call. Use events only.

---

## Events & Signals

```lua
Players.PlayerAdded:Connect(fn)    -- ✓
Players.PlayerRemoving:Connect(fn) -- ✓
lp.CharacterAdded:Connect(fn)      -- ✗ FAILS (confirmed broken)
lp.CharacterRemoving:Connect(fn)   -- ✗ FAILS
Signal:Once(fn)                    -- ✗ fails
Signal.Wait                        -- ✗ nil (not a method at all)
RS.Heartbeat:Connect(fn)           -- ✓
RS.RenderStepped:Connect(fn)       -- ✓
RS.Stepped:Connect(fn)             -- ✓
```

---

## Instance Methods

### Working
```lua
FindFirstChild, FindFirstChildOfClass, FindFirstChildWhichIsA  -- ✓
WaitForChild (with timeout)  -- ✓
GetChildren, GetDescendants  -- ✓
IsA, IsDescendantOf          -- ✓
GetFullName                  -- ✓
ClassName, Name, Parent      -- ✓ property reads
GetAttributes                -- ✓ returns table
```

### Broken
```lua
SetAttribute / GetAttribute  -- SetAttribute silently no-ops. GetAttribute returns nil regardless of type. Do not use.
Clone         -- fails
IsAncestorOf  -- fails
Destroy       -- untested
Instance.new  -- fails — cannot create new Roblox Instances
```

> `IsA()` can return unexpected values — always compare with `== true` explicitly.

---

## Players & LocalPlayer

```lua
lp.Name         -- ✓
lp.DisplayName  -- ✗ nil
lp.UserId       -- ✗ nil
lp.AccountAge   -- ✗ nil
lp.Team         -- ✗ nil
lp.TeamColor    -- ✗ nil

lp:GetMouse()    -- ✓
mouse.X, mouse.Y -- ✓ screen coordinates
mouse.Hit        -- ✗ nil
mouse.Target     -- ✗ nil
mouse.UnitRay    -- ✗ nil
```

> Most LocalPlayer properties beyond `.Name` are nil. Use the player dump pattern for AccountAge etc.

### Humanoid

```lua
hum.WalkSpeed    -- ✓ readable
hum.JumpPower    -- ✓ readable
hum.JumpHeight   -- ✓ readable
hum.AutoRotate   -- ✓ readable
hum.Health       -- ✓ readable (but use memory for reliability)

hum.WalkSpeed = x    -- ✗ write FAILS — use memory_write
hum.AutoRotate = x   -- ✗ write FAILS — use memory_write
hum:GetState()       -- ✗ FAILS on all humanoids
hum:GetPlayingAnimationTracks() -- ✗ FAILS on all humanoids
```

### What Replicates to Client vs What Doesn't

**DOES replicate (readable on other players):**
- Character model and all children (Parts, Attachments, Motor6Ds)
- Humanoid (Health, MaxHealth readable via memory)
- HumanoidRootPart.Position, Velocity
- StringValue, NumberValue, BoolValue, IntValue contents
- Instance names and class names

**DOES NOT replicate:**
- Animator children (AnimationTracks not visible via API)
- `Humanoid:GetState()` — fails on all
- `Humanoid:GetPlayingAnimationTracks()` — fails on all

---

## Camera

```lua
cam.ViewportSize   -- ✓ Vector2
cam.FieldOfView    -- ✓ number
cam.Position       -- ✓ Vector3 (camera world position)

cam.CFrame              -- ✗ nil
cam.Focus               -- ✗ nil
cam.CameraType          -- ✗ nil
cam.NearPlaneZ          -- ✗ nil
cam.DiagonalFieldOfView -- ✗ nil

cam:WorldToScreenPoint(v3)  -- ✗ FAILS — use global WorldToScreen() instead
cam:ScreenPointToRay(x, y)  -- ✗ FAILS
cam:ViewportPointToRay(x, y) -- ✗ FAILS
```

Only `ViewportSize`, `FieldOfView`, and `Position` are accessible. `cam.CFrame` is nil — use `hrp.CFrame.LookVector` as an approximation for camera direction, or read camera position from memory if `cam.Address` is available.

> Use the global `WorldToScreen(worldPos)` — never `cam:WorldToScreenPoint()`.

---

## File System

All filesystem functions confirmed working:

```lua
writefile(path, content)     -- ✓ saves to C:\matcha\workspace\
readfile(path)               -- ✓ (round-trip confirmed)
appendfile(path, content)    -- ✓
isfile(path)                 -- ✓ returns true/false correctly
isfolder(path)               -- ✓
makefolder(path)             -- ✓
listfiles(path)              -- ✓ returns table (confirmed working — remove old caveat)
delfile(path)                -- ✓ actually removes file
delfolder(path)              -- ✓
setclipboard(text)           -- ✓
```

---

## Matcha UI System

Full menu framework via the global `UI`.

```lua
UI.AddTab("Tab Name", function(tab)
    local sec = tab:Section("Section Name", "Left")   -- or "Right"
    local secTabbed = tab:Section("Name", "Left", {"Page 1", "Page 2"}, maxHeight)

    if secTabbed.page == 0 then ... end
    if secTabbed.page == 1 then ... end

    sec:Toggle("id", "Label", defaultBool, callback)
    sec:Keybind("id", 0x46, "toggle")   -- or "hold", "always", "click"
    sec:SliderInt("id", "Label", min, max, default, callback)
    sec:SliderFloat("id", "Label", min, max, default, "%.1f", callback)
    sec:Combo("id", "Label", {"Option1", "Option2"}, defaultIndex, callback)
    sec:Button("Label", callback)
    sec:Button("Label", width, height, callback)
    sec:InputText("id", "Label", default, callback)
    sec:ColorPicker("id", r, g, b, a, callback)
    sec:ColorPicker2("id1", {r,g,b,a}, "id2", {r,g,b,a}, callback)
    sec:Text("some text")
    sec:Tip("tooltip for previous widget")
    sec:Spacing()
end)

UI.RemoveTab("Tab Name")
UI.GetValue("id")       -- read any widget value
UI.SetValue("id", val)  -- write any widget value
```

### Keybind Widget Methods

```lua
local kb = sec:Keybind("id", 0x46, "toggle")
kb:IsActive()
kb:GetKey()
kb:SetKey(vk)
kb:GetKeyName()                            -- "f", "lmb", etc.
kb:GetType()                               -- "toggle", "hold", "always", "click"
kb:SetType(str)
kb:AddToHotkey("Label", "toggle_id")       -- show in hotkey overlay when toggle is ON
kb:RemoveFromHotkey()
```

### Combo Widget Methods

```lua
local c = sec:Combo("id", "Label", items)
c:Add("item")
c:Remove("item")
c:Clear()
c:GetItems()
c:GetText()
c:SetValue(index)
```

### Widget Value Types

| Widget | Value type |
|--------|-----------|
| Toggle | bool |
| SliderInt | int |
| SliderFloat | float |
| Combo | int (0-based) |
| InputText | string |
| ColorPicker | r, g, b, a |
| Keybind | bool |

### Notification

```lua
notify("message", "title", durationSeconds)
```

More reliable than `Drawing.new("Text")` which has a known rendering bug.

---

## UILib (External Library Pattern)

Some scripts load a full UI library from a remote URL instead of using the built-in `UI` global.

```lua
local LibPath = "C:/matcha/workspace/library.lua"
if not isfile(LibPath) then
    local src = game:HttpGet("https://raw.githubusercontent.com/catowice/p/refs/heads/main/library.lua")
    if src and type(src) == "string" and #src > 100 then
        writefile(LibPath, src)
    end
end
local UILib = require(LibPath)
```

### UILib API

```lua
UILib:SetWatermarkEnabled(false)
UILib:SetMenuTitle("Title")
UILib:SetMenuSize(Vector2.new(w, h))
UILib:CenterMenu()
UILib:Step()                            -- must be called every frame in main loop
UILib:Notification("message", seconds)
UILib:CreateSettingsTab("Settings")
UILib:RegisterActivity(function() return "status string" end)

local tab = UILib:Tab("Tab Name")
local sec = tab:Section("Section Name")

sec:Toggle("Label", default, callback)
sec:Slider("Label", default, step, min, max, "unit", callback)
sec:Dropdown("id", {default}, {options}, multiselect, callback)

local tog = sec:Toggle("Label", default, callback)
tog:AddColorpicker("Label", Color3, showAlpha, callback)

UILib.GetValue("id")
UILib.SetValue("id", val)
```

### Mouse Position Override

UILib may need its mouse position patched manually:

```lua
local ok, mouse = pcall(function() return Player:GetMouse() end)
UILib._GetMousePos = function(self)
    if ok and mouse then return Vector2.new(mouse.X, mouse.Y) end
    return Vector2.new(0, 0)
end
```

### Theme & Settings

```lua
UILib._theming.accent = Color3.fromRGB(255, 105, 180)

-- Remove unwanted Settings tab items
local menuItems = UILib._tree["Settings"]._items["Menu"]._items
menuItems[1].label = "Menu key"
table.remove(menuItems, 4)
table.remove(menuItems, 3)
table.remove(menuItems, 2)
```

### Main Loop with UILib

```lua
while true do
    UILib:Step()
    -- your per-frame logic
    task.wait()
end
```

### Launching a Script from UILib

```lua
task.spawn(loadstring(game:HttpGet(url .. "?cache=" .. tostring(os.time()))))
while true do task.wait(60) end   -- keep script alive
```

`task.spawn` wraps `loadstring` so errors don't crash the loader. The infinite `task.wait` loop keeps spawned threads alive.

---

## MemoryManager Module

Some scripts load a `MemoryManager` module from a remote URL.

```lua
local MemPath = "C:/matcha/workspace/Modules/MemoryManager.lua"
if not isfile(MemPath) then
    local src = game:HttpGet("https://raw.githubusercontent.com/thelucas128/Macha/refs/heads/main/MemoryManagerFixed.luau")
    if src and type(src) == "string" and #src > 100 then
        writefile(MemPath, src)
    end
end
local MemoryManager = require(MemPath)
```

### Confirmed Methods

```lua
MemoryManager.GetRotationMatrix(part)       -- returns rotation matrix table indexed [0]-[8]
MemoryManager.GetGuiObjectRotation(address) -- returns rotation angle of a GuiObject (degrees)
```

`GetRotationMatrix` returns a flat table with indices 0–8 (column-major 3×3):
- `[0],[3],[6]` = right vector components (X axis)
- `[1],[4],[7]` = up vector components (Y axis)
- `[2],[5],[8]` = look/back vector components (Z axis)

Always nil-check the result — returns nil if the part address is invalid.

---

## Roblox API — What's Not Available

```lua
TweenInfo.new        -- nil (TweenService accessible but unusable)
Enum.EasingStyle     -- nil
Enum.EasingDirection -- nil
Enum.HumanoidStateType -- nil
Enum.Material        -- nil
-- Only Enum.KeyCode is available

Ray.new              -- fails
workspace:Raycast    -- fails
workspace:FindPartOnRay -- fails
Random.new           -- fails
UDim2.new            -- fails
NumberRange.new      -- fails
Instance.new("Part") -- fails — cannot create new Instances
```

`PathfindingService` is accessible (userdata) but `CreatePath()` fails — same situation as TweenService. Cannot use Roblox pathfinding API at all.

`RemoteEvent` and `RemoteFunction` instances are accessible but none of their methods exist (`FireServer`, `OnClientEvent`, `InvokeServer` etc. all nil). Remote interaction is not currently possible from Matcha.

---

## Getting Ping

**Use `GetPingValue()`** — the Stats service workaround returns 0 in Matcha.

```lua
-- NEW — correct
local ping = GetPingValue()  -- returns ms as number, e.g. 114

-- OLD — broken in Matcha, returns 0, remove this
local function GetPing()
    local ok, v = pcall(function()
        return game:GetService("Stats").Network.ServerStatsItem["Data Ping"].Value
    end)
    return (ok and tonumber(v)) or 0
end
```

---

## Executor & Identity

```lua
identifyexecutor()   -- returns "Matcha", "1.0.0"
base64encode(str)    -- ✓ ("hello" → "aGVsbG8=")
base64decode(str)    -- ✓ (round-trip confirmed)
getbase()            -- ✓ returns non-zero number (Roblox base address)
getfflag(k)          -- ✓ returns "0" for unknown flags
setfflag(k, v)       -- ✗ THROWS — do not use
```

### run_secure / create_run_secure

Both take **base64-encoded Luau bytecode**, not Lua source strings:

```lua
-- run_secure executes compiled bytecode encoded as base64
local scripts  = getscripts()
local bytecode = getscriptbytecode(scripts[1])
local encoded  = base64encode(bytecode)
run_secure(encoded)

-- create_run_secure(name, base64_bytecode) — returns a string handle
```

`string.dump` does not exist in Matcha — use `getscriptbytecode` to obtain valid bytecode.

### RegisterModel

```lua
local handle = RegisterModel({ entry = someInstance })
-- handle.Remove()        -- unregister
-- handle.__entry_addr    -- memory address of the registered Instance
```

---

## Global Functions Reference

```lua
-- Type checking
typeof(value)         -- Roblox type names: "Vector3", "CFrame", "Instance", "number", etc.
                      -- Use typeof for Roblox objects, type() for Lua primitives

-- Timing
tick()                -- session uptime in seconds (NOT Unix time, NOT os.clock)
os.time()             -- Unix timestamp (use for real timestamps)
os.clock()            -- high-resolution timer

-- Window state
isrbxactive()         -- bool, true if Roblox window is focused

-- Logging
warn(...)             -- like print but visually distinct in Matcha console
printl(...)           -- alternative print
print(...)            -- standard

-- Game info
getgamename()         -- returns game name string, e.g. "[UP] Just a baseplate."

-- Memory
gcinfo()              -- current Lua memory usage in KB

-- Proxy objects
newproxy(hasMetatable) -- creates blank userdata; newproxy(true) gives editable metatable

-- Environment
getfenv(n)            -- returns environment of call stack level n or function
setfenv(fn, env)      -- sets environment of a function, returns the function
                      -- setfenv on loadstring chunks CRASHES — use _G pattern instead

-- HTTP aliases
httpget(url)          -- alias for game:HttpGet
httppost(url, ...)    -- alias for game:HttpPost

-- Misc
setrobloxinput(...)   -- exists; tested but purpose unknown. Does NOT block InputBegan, iskeypressed, or change isrbxactive(). Avoid calling with anything other than true/false.
create_run_secure(...)
RegisterModel(table)
errorl(fn)            -- exists, purpose unclear
```

### typeof vs type

```lua
type(Vector3.new())     -- "userdata"
typeof(Vector3.new())   -- "Vector3"
type(CFrame.new())      -- "userdata"
typeof(CFrame.new())    -- "CFrame"
type(player)            -- "userdata"
typeof(player)          -- "Instance"
typeof(1)               -- "number"   (same as type)
typeof("str")           -- "string"
```

### newproxy Pattern

```lua
local function makeInterface(methods)
    local proxy = newproxy(true)
    local mt = getmetatable(proxy)
    mt.__index = methods
    mt.__tostring = function() return "Interface" end
    return proxy
end

local obj = makeInterface({
    greet = function(self) return "hello" end
})
```

### getfenv / setfenv

```lua
-- Custom isolated environment
local env = { x = 42 }
local f = setfenv(function() return x end, env)
f()  -- 42

-- Environment with _G fallback
local env = setmetatable({}, { __index = _G })
env.myVar = 99
local f = setfenv(function() return myVar + GetPingValue() end, env)
f()  -- works

-- getfenv() in main thread returns _G
getfenv() == _G  -- true
```

---

## Additional Libraries

### bit32

Full Roblox `bit32` library available:

```lua
bit32.band(a, b, ...)          -- AND
bit32.bor(a, b, ...)           -- OR
bit32.bxor(a, b, ...)          -- XOR
bit32.bnot(a)                  -- NOT (32-bit unsigned result — bnot(0) = 4294967295)
bit32.lshift(a, n)             -- left shift
bit32.rshift(a, n)             -- right shift (logical)
bit32.arshift(a, n)            -- right shift (arithmetic)
bit32.lrotate(a, n)
bit32.rrotate(a, n)
bit32.btest(a, b)              -- true if AND result is non-zero
bit32.extract(n, field, width)
bit32.replace(n, v, field, width)
bit32.countlz(n)               -- count leading zeroes
bit32.countrz(n)               -- count trailing zeroes
bit32.byteswap(n)              -- reverse byte order
```

`bit32.band(addr, 0xFFFFFFFF)` clamps a number to 32-bit unsigned — useful before memory writes.

### buffer

Full Roblox buffer library for structured binary data:

```lua
local b = buffer.create(16)
buffer.writeu8(b, offset, value)    -- unsigned 8-bit
buffer.writeu16(b, offset, value)
buffer.writeu32(b, offset, value)
buffer.writei8(b, offset, value)    -- signed variants
buffer.writei16(b, offset, value)
buffer.writei32(b, offset, value)
buffer.writef32(b, offset, value)   -- float32
buffer.writef64(b, offset, value)   -- float64
buffer.writestring(b, offset, str)
buffer.writebits(b, offset, ...)
buffer.readu8(b, offset)            -- read back (same pattern for all types)
buffer.len(b)
buffer.copy(dst, dstOffset, src, srcOffset, count)
buffer.fill(b, offset, value, count)
buffer.tostring(b)
buffer.fromstring(str)
```

Use `buffer` for building multi-field memory write payloads.

### utf8

```lua
utf8.len(str)                  -- character count (not byte count)
utf8.char(codepoint, ...)      -- codepoint(s) to string
utf8.codepoint(str, i, j)      -- string to codepoint(s)
utf8.codes(str)                -- iterator over codepoints
utf8.offset(str, n)            -- byte offset of nth character
utf8.charpattern               -- pattern matching one UTF-8 character
```

### vector (native Luau type)

Significantly faster than `Vector3` for tight computation loops. Returns `vector` typed values — **not interoperable with `Vector3`**.

```lua
vector.create(x, y, z)    -- type = "vector", NOT "userdata"
vector.magnitude(v)
vector.normalize(v)
vector.dot(a, b)
vector.cross(a, b)
vector.abs(v)
vector.floor(v)
vector.ceil(v)
vector.sign(v)
vector.clamp(v, min, max)
vector.angle(a, b)
vector.min(a, b)
vector.max(a, b)
vector.zero
vector.one

-- Component access: both lowercase and uppercase work
local v = vector.create(1, 2, 3)
v.x  -- 1
v.X  -- 1 (also works)
```

**Performance comparison (100k iterations):**

| Operation | Time |
|-----------|------|
| `math.sqrt` (manual) | ~129ms |
| `Vector3.Magnitude` | ~49ms |
| `vector.magnitude` | ~6ms |
| `Vector3:Dot` | ~110ms |
| `vector.dot` | ~10ms |

Converting 100k `vector` → `Vector3` takes ~29ms. Convert only when required (e.g. `WorldToScreen`):

```lua
local vl  = vector.create(x, y, z)
local mag = vector.magnitude(vl)
local dir = vector.normalize(vl)

-- Convert to Vector3 only when required
local v3 = Vector3.new(vl.x, vl.y, vl.z)
local sc, on = WorldToScreen(v3)
```

### String Metatable Extensions

The string metatable is accessible and writable:

```lua
local mt = getmetatable("")
mt.__index.trim = function(s)
    return s:match("^%s*(.-)%s*$")
end
mt.__index.startsWith = function(s, prefix)
    return s:sub(1, #prefix) == prefix
end
mt.__index.split = function(s, sep)
    local parts = {}
    for part in s:gmatch("([^" .. sep .. "]+)") do
        table.insert(parts, part)
    end
    return parts
end

-- After adding: all strings have these methods
"  hello  ":trim()                 -- "hello"
"hello world":startsWith("hello")  -- true
```

Extensions persist for the entire script session — add them once at the top.

---

## ESP Patterns

### 3D Box ESP

```lua
local BoxEdges = {
    {1,2},{3,4},{1,3},{2,4},   -- bottom face
    {5,6},{7,8},{5,7},{6,8},   -- top face
    {1,5},{2,6},{3,7},{4,8}    -- vertical edges
}

local function GetCorners3D(part, pos)
    if not pos then return {} end
    local sx, sy, sz = part.Size.X/2, part.Size.Y/2, part.Size.Z/2
    local m = MemoryManager.GetRotationMatrix(part)
    local r = m and Vector3.new(m[0],m[3],m[6])*sx or Vector3.new(sx,0,0)
    local u = m and Vector3.new(m[1],m[4],m[7])*sy or Vector3.new(0,sy,0)
    local b = m and Vector3.new(m[2],m[5],m[8])*sz or Vector3.new(0,0,sz)
    return {
        pos-r+u+b, pos+r+u+b, pos-r-u+b, pos+r-u+b,
        pos-r+u-b, pos+r+u-b, pos-r-u-b, pos+r-u-b
    }
end

-- Per frame: project all 8 corners
local pts, allOn = {}, true
for c = 1, 8 do
    local sc, on = WorldToScreen(corners[c])
    if not on or not sc then allOn = false
    else pts[c] = Vector2.new(math.floor(sc.X+0.5), math.floor(sc.Y+0.5)) end
end
if allOn then
    for l = 1, 12 do
        local e = BoxEdges[l]
        lines[l].From, lines[l].To = pts[e[1]], pts[e[2]]
        lines[l].Visible = true
    end
end

-- Cache corners — only recompute when position changes
if pos ~= cache.CachedPos then
    cache.Corners = GetCorners3D(part, pos)
    cache.CachedPos = pos
end
```

### Circle ESP (3D Ground Ring)

```lua
local CircleSegments = 16
local CircleMults = {}
for i = 1, CircleSegments do
    local angle = (i / CircleSegments) * (math.pi * 2)
    CircleMults[i] = { x = math.cos(angle), z = math.sin(angle) }
end

local radius = 2.5
local pts, allOn = {}, true
for j = 1, CircleSegments do
    local m = CircleMults[j]
    local sc, on = WorldToScreen(pos + Vector3.new(m.x * radius, -3, m.z * radius))
    if not on or not sc then allOn = false
    else pts[j] = Vector2.new(math.floor(sc.X+0.5), math.floor(sc.Y+0.5)) end
end
if allOn then
    for j = 1, CircleSegments do
        local nextIdx = (j % CircleSegments) + 1
        lines[j].From = pts[j]
        lines[j].To   = pts[nextIdx]
        lines[j].Visible = true
    end
end
-- The -3 Y offset drops the ring to foot level
```

### Gradient Tracer

```lua
local c1, c2 = Config.TracerColor, Config.TracerColor2
local dr, dg, db = c2.R-c1.R, c2.G-c1.G, c2.B-c1.B
for j = 1, segments do
    local t = j / segments
    lines[j].Color = Color3.new(c1.R + dr*t, c1.G + dg*t, c1.B + db*t)
end
```

### Drawing Cache / Cleanup Pattern

```lua
local PlayerDrawings = {}

-- Create on first sight
if not PlayerDrawings[name] then
    PlayerDrawings[name] = {
        Name  = Drawing.new("Text"),
        Lines = {}
    }
end

-- Hide when not needed (don't Remove — reuse next frame)
cache.Name.Visible = false

-- Remove when player leaves
for cachedName, cache in pairs(PlayerDrawings) do
    if not activePlayers[cachedName] then
        cache.Name:Remove()
        for _, line in pairs(cache.Lines) do line:Remove() end
        PlayerDrawings[cachedName] = nil
    end
end
```

---

## Gameplay Patterns

### UI Object Alignment Check

```lua
local function AreUIObjectsAligned(ObjectA, ObjectB)
    local posA, sizeA = ObjectA.AbsolutePosition, ObjectA.AbsoluteSize
    local posB, sizeB = ObjectB.AbsolutePosition, ObjectB.AbsoluteSize
    local centerAX = posA.X + (sizeA.X / 2)
    local centerAY = posA.Y + (sizeA.Y / 2)
    local centerBX = posB.X + (sizeB.X / 2)
    local centerBY = posB.Y + (sizeB.Y / 2)
    local diffX = centerAX - centerBX
    local diffY = centerAY - centerBY
    local distance = math.sqrt(diffX^2 + diffY^2)
    -- AABB overlap check
    local isAligned = (math.abs(diffX) < (sizeA.X + sizeB.X) / 2)
                  and (math.abs(diffY) < (sizeA.Y + sizeB.Y) / 2)
    return isAligned, distance
end
```

> **Note:** Requires `AbsolutePosition` and `AbsoluteSize` to be accessible on the objects — untested in Matcha. These properties exist on Roblox GUI objects but may be nil via the Matcha API.

### ScreenGui Enabled Check via Memory

```lua
local OffsetsJSON = game:HttpGet("https://offsets.ntgetwritewatch.workers.dev/offsets.json")
local Offsets = game:GetService("HttpService"):JSONDecode(OffsetsJSON)

local function IsScreenGuiEnabled(screenGui)
    if not screenGui then return false end
    local status = memory_read("byte", screenGui.Address + Offsets.ScreenGuiEnabled)
    return tonumber(status) ~= 0
end
```

### Color Scan (Brute Force)

Scans memory for valid RGB float triplets — useful for finding color offsets on unknown instances:

```lua
local function BruteForceColor(address, range)
    range = range or 1024
    for offset = 0, range, 4 do
        local r = memory_read("float", address + offset)
        local g = memory_read("float", address + offset + 4)
        local b = memory_read("float", address + offset + 8)
        if type(r)=="number" and type(g)=="number" and type(b)=="number" then
            local valid = r>=0.0001 and r<=1 and g>=0.0001 and g<=1 and b>=0.0001 and b<=1
            local white = r==1 and g==1 and b==1
            if valid and not white then
                print(string.format("COLOR [0x%X] R:%.3f G:%.3f B:%.3f", offset, r, g, b))
            end
        end
    end
end
```

### Text Color via Memory

Text color offset confirmed at `Address + 0xE70`:

```lua
local function GetTextColor(address)
    if not address or address == 0 then return nil end
    local r = memory_read("float", address + 0xE70)
    local g = memory_read("float", address + 0xE70 + 4)
    local b = memory_read("float", address + 0xE70 + 8)
    return Color3.new(r, g, b)
end
```

### Color Comparison with Tolerance

```lua
local function ColorsMatch(a, b, tolerance)
    tolerance = tolerance or 0.1
    if not a or not b then return false end
    return math.abs(a.R-b.R) <= tolerance
       and math.abs(a.G-b.G) <= tolerance
       and math.abs(a.B-b.B) <= tolerance
end
```

### Gravity Control via Memory

```lua
local worldPtr = memory_read("uintptr_t", workspace.Address + 0x3D8)
local function setGravity(gravity)
    memory_write("float", worldPtr + 0x1D0, gravity)
end
setGravity(10)   -- default Roblox gravity is 196.2
setGravity(0)    -- zero gravity
setGravity(196)  -- default
```

> **Note:** `workspace.Address + 0x3D8` is a pointer to the physics world. The gravity float sits at `worldPtr + 0x1D0`. These offsets may be version-specific.

### loadstring Hook — Dump Obfuscated Scripts

```lua
local old_loadstring = loadstring
loadstring = function(str, ...)
    if type(str) == "string" and #str > 0 then
        setclipboard(str)
        notify("dumped to clipboard (" .. #str .. " chars)", "loadstring hook", 4)
    end
    return old_loadstring(str, ...)
end
-- Do NOT hook string.char — crashes Matcha with thousands of prints
```

---

## Drawing-Based Animated UI

A pattern for building fully animated, interactive Drawing overlays without UILib.

### Rounded Rectangle

No native rounded rectangle in Matcha. Simulate with two overlapping Squares and four corner Circles:

```lua
local function layoutRoundedRect(s1, s2, c1, c2, c3, c4, x, y, w, h, r)
    r = math.min(r, math.floor(math.min(w, h) / 2))
    s1.Position = Vector2.new(x+r, y);   s1.Size = Vector2.new(w-r*2, h)
    s2.Position = Vector2.new(x, y+r);   s2.Size = Vector2.new(w, h-r*2)
    c1.Position = Vector2.new(x+r,   y+r);   c1.Radius = r
    c2.Position = Vector2.new(x+w-r, y+r);   c2.Radius = r
    c3.Position = Vector2.new(x+r,   y+h-r); c3.Radius = r
    c4.Position = Vector2.new(x+w-r, y+h-r); c4.Radius = r
end

-- Border lines connect flat edges between corners
bL1.From = Vector2.new(x+r, y);    bL1.To = Vector2.new(x+w-r, y)
bL2.From = Vector2.new(x+r, y+h);  bL2.To = Vector2.new(x+w-r, y+h)
bL3.From = Vector2.new(x, y+r);    bL3.To = Vector2.new(x, y+h-r)
bL4.From = Vector2.new(x+w, y+r);  bL4.To = Vector2.new(x+w, y+h-r)
```

### Scale-In Animation

```lua
local dur, t0 = 0.4, tick()
while tick()-t0 < dur do
    local p  = (tick()-t0)/dur
    local ep = 1-(1-p)^3    -- cubic ease-out
    local cw = math.max(2, math.floor(CW*ep))
    local ch = math.max(2, math.floor(CH*ep))
    layoutRoundedRect(...)
    task.wait(0.016)
end
```

### Slide-In + Fade-In with Stagger

```lua
-- contentItems = list of {obj, bx, by, delay}
local slideOff = 20
while tick()-t0 < totalDur do
    local elapsed = tick() - t0
    for _, ci in ipairs(contentItems) do
        local t = elapsed - (ci.delay or 0)
        if t < 0 then
            ci.obj.Transparency = 0
        elseif t < slideDur then
            local ep = 1-(1-(t/slideDur))^3
            ci.obj.Transparency = ep
            ci.obj.Position = Vector2.new(ci.bx, ci.by + math.floor(slideOff*(1-ep)))
        else
            ci.obj.Transparency = 1
            ci.obj.Position = Vector2.new(ci.bx, ci.by)
        end
    end
    task.wait(0.016)
end
```

### Button Hover Scale

```lua
btn.targetScale = onHover and 1.08 or 1.0
btn.curScale = btn.curScale + (btn.targetScale - btn.curScale) * 0.15
layoutBtn(btn, btn.curScale)
```

### Click Bounce Animation

```lua
-- t goes 0→1 over 0.4s
if     t < 0.25 then sc = lerp(1.08, 0.88, easeOut(t/0.25))
elseif t < 0.55 then sc = lerp(0.88, 1.06, easeOut((t-0.25)/0.3))
elseif t < 0.80 then sc = lerp(1.06, 0.97, easeOut((t-0.55)/0.25))
else                 sc = lerp(0.97, 1.00, easeOut((t-0.80)/0.2))
end
```

### Draggable Card

```lua
local _drg, _dox, _doy = false, 0, 0

if m1 and onCard and not onButton then
    _drg = true; _dox = mx; _doy = my
end

if _drg then
    local dx, dy = mx - _dox, my - _doy
    scx = scx + dx; scy = scy + dy
    _dox = mx; _doy = my
end
```

### Mouse Hit Testing

```lua
local function ins(mx, my, rx, ry, rw, rh)
    return mx >= rx and mx <= rx+rw and my >= ry and my <= ry+rh
end
```

### Drawing Object Pool

```lua
local dObjs = {}
local function mk(typ, props)
    local o = Drawing.new(typ)
    for k, v in pairs(props) do o[k] = v end
    table.insert(dObjs, o)
    return o
end
local function cleanup()
    for _, o in ipairs(dObjs) do pcall(function() o:Remove() end) end
    table.clear(dObjs)
end
```

### Fade-Out on Exit

```lua
local snap = {}
for _, o in ipairs(dObjs) do table.insert(snap, o) end
local t0, dur = tick(), 0.3
while tick()-t0 < dur do
    local ep = (tick()-t0)/dur
    for _, o in ipairs(snap) do pcall(function() o.Transparency = 1-ep end) end
    task.wait(0.016)
end
cleanup()
```

### Font Fallback

```lua
local FNT = Drawing.Fonts.Monospace
pcall(function() FNT = Drawing.Fonts.System end)
local FNTB = FNT
pcall(function() FNTB = Drawing.Fonts.SystemBold end)
```

---

## Utility Patterns

### Position HUD

```lua
local text = Drawing.new("Text")
text.Size     = 16
text.Position = Vector2.new(100, 100)
text.Outline  = true
text.Visible  = true

while true do
    local char = game:GetService("Players").LocalPlayer.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        local pos = char.HumanoidRootPart.Position
        text.Text = string.format("X: %.1f  Y: %.1f  Z: %.1f", pos.X, pos.Y, pos.Z)
    end
    task.wait()
end
```

### GetPing (current)

```lua
-- Simple one-liner
local ping = GetPingValue()   -- returns ms as number
```

---

## Safe Coding Patterns

### Always pcall Remote Instance Reads

```lua
local ok, val = pcall(function() return instance.SomeProperty end)
if ok and val then ... end

-- pcall on IsA (can return weird values in Matcha)
local ok, result = pcall(function() return instance:IsA("BasePart") end)
if ok and result == true then ... end  -- explicit true check
```

> `pcall` returning `true` does not guarantee the value isn't nil in Matcha — always check both: `if ok and value then`.

### Safe Chained FindFirstChild

```lua
local function SafeFind(parent, ...)
    if not parent then return nil end
    for _, name in ipairs({...}) do
        parent = parent:FindFirstChild(name)
        if not parent then return nil end
    end
    return parent
end

local healthBar = SafeFind(LocalPlayer, "PlayerGui", "Main", "Health", "Bar")
```

### Squared Distance (avoid math.sqrt in tight loops)

```lua
local function distSq(a, b)
    local dx = b.X - a.X
    local dy = b.Y - a.Y
    local dz = b.Z - a.Z
    return dx*dx + dy*dy + dz*dz
end

if distSq(posA, posB) < (RANGE * RANGE) then
    -- in range
end
```

### Defer LocalPlayer Reads

```lua
-- WRONG — LocalPlayer can be nil at script start
local LocalPlayer = Players.LocalPlayer  -- at top level

-- CORRECT — fetch inside functions
local function doThing()
    local LocalPlayer = Players.LocalPlayer
    if not LocalPlayer then return end
    ...
end
```

### Use next Instead of ipairs for Non-Contiguous Tables

```lua
for k, v in next, myTable do ... end
```

### Memory Pointer Helpers

```lua
local function readStr(addr)
    if not addr or addr <= 4096 then return nil end
    local ok, v = pcall(memory_read, "string", addr)
    return ok and v or nil
end

local function readPtr(addr)
    if not addr or addr <= 4096 then return nil end
    local ok, v = pcall(memory_read, "uintptr_t", addr)
    return (ok and v and v > 4096) and v or nil
end
```

---

## Performance Tips

### Localize Globals in Tight Loops

```lua
local math_floor  = math.floor
local math_cos    = math.cos
local math_sin    = math.sin
local math_sqrt   = math.sqrt
local math_pi2    = math.pi * 2
local Vector2_new = Vector2.new
local Vector3_new = Vector3.new
local Color3_new  = Color3.new
local Drawing_new = Drawing.new
local os_clock    = os.clock
local task_spawn  = task.spawn
local task_wait   = task.wait
local WTS         = WorldToScreen
local mem_read    = memory_read
```

### Round Screen Positions to Integers

Eliminates sub-pixel blur on Drawing lines/text:

```lua
local function roundVec2(v)
    if not v then return Vector2.new(0, 0) end
    return Vector2.new(math.floor(v.X + 0.5), math.floor(v.Y + 0.5))
end
```

### vector Library Over Vector3 for Computation

See [vector Library](#vector-native-luau-type) section for benchmarks. Use `vector` for inner loops, convert to `Vector3` only when calling `WorldToScreen` or API methods.

---

## Roblox Engine Physics Validation — Memory Write Safety

### How Roblox Server Validation Works

This is **not game-specific anticheat** — it is Roblox's own engine-level physics validation that applies to every game on the platform regardless of whether the developer implemented any anticheat. The server validates **observable behaviour**, not memory values directly. It compares the client's reported position delta per tick against the WalkSpeed the character should have. If displacement is impossible for the given speed, the server kicks with **error code 268** ("Kicked by server" — intentional engine rejection, not a crash or ban).

### What Gets You Kicked

**WalkSpeed writes while moving** — the only confirmed kick trigger.

```lua
-- DANGEROUS — write this then move
memory_write("float", addr + HUM.WalkSpeed, 32)  -- kick if you walk
```

### What Does NOT Get You Kicked

Tested at 2× default values, held for 2+ seconds while standing still, no kick:
- `Health = 200` while `MaxHealth = 100`
- `MaxHealth = 200`
- `JumpPower = 100`
- `JumpHeight = 14.4`
- All 5 fields written simultaneously while **standing still**

### The Persistent Cross-Game Kick

When WalkSpeed is written and you move, the kick (error 268) can corrupt the Roblox client's movement state. Every new server you join will also kick you until you **fully restart the Roblox client**. This is not an account ban — it clears on client restart.

### Safe Memory Write Patterns

```lua
-- Safe: write, stand still, restore before moving
local orig = memory_read("float", addr + HUM.WalkSpeed)
memory_write("float", addr + HUM.WalkSpeed, 32)
-- do something that doesn't require movement
memory_write("float", addr + HUM.WalkSpeed, orig)

-- Safe: CFrame teleport instead of WalkSpeed for repositioning
hrp.CFrame = hrp.CFrame + Vector3.new(0, 0, -50)  -- not validated the same way

-- Safe: Health, MaxHealth, JumpPower, JumpHeight writes
memory_write("float", addr + HUM.Health,    200)
memory_write("float", addr + HUM.JumpPower, 100)
```

### Offset Safety Table

| Offset | Field | Write Safety |
|--------|-------|-------------|
| 404 | Health | ✅ Safe — server doesn't validate HP bounds |
| 436 | MaxHealth | ✅ Safe |
| 428 | JumpHeight | ✅ Safe |
| 432 | JumpPower | ✅ Safe |
| 420 | AutoRotate (bool-float) | ⚠ Unknown — no kick in isolation, but avoid |
| 440 | MaxSlopeAngle | ⚠ Unknown |
| 468 | WalkSpeed | ❌ DANGEROUS if moving — causes error 268 + persistent cross-game kick |

**Offset 420 — AutoRotate:** Holds `1.0` (enabled) or `0.0` (disabled) as a float. Writing `0` disables automatic character rotation. Does not cause kicks in isolation but produces visible behaviour change. Treat as unknown risk — avoid in production scripts.

---


## General Tips

- Wrap ALL property reads on remote instances in `pcall` — Matcha can throw instead of returning nil
- `pcall` returning `true` does not mean value isn't nil — always check `if ok and value then`
- `setclipboard()` is useful for extracting data during debugging
- `Drawing.new("Text")` is confirmed working — earlier bug reports were incorrect
- `task.wait()` stacking causes timing issues — keep waits simple
- `string.format` works normally
- `os.clock()` works for timing; `tick()` is session uptime (not Unix time); `os.time()` for timestamps
- `math` library works fully
- `continue` keyword works inside loops
- `goto` is not supported — use nested ifs instead
- Scripts crash with "attempt to index nil with 'Name'" when `LocalPlayer` is nil at script start — always defer reads into functions
- `Color3.fromRGB` takes 0–255, `Color3.new` takes 0–1, `BrickColor.Color` returns 0–1 — don't mix them
- `IsA()` can return unexpected values — always compare with `== true` explicitly
- Use `typeof(v) == "Vector3"` instead of `type(v) == "userdata"` for cleaner type checking
- `isrbxactive()` can gate input simulation — only send keys when window is focused
- `bit32.band(addr, 0xFFFFFFFF)` clamps a number to 32-bit unsigned before memory writes
- `buffer` is the cleanest way to build multi-field memory write payloads
- `warn()` output is visually distinct from `print()` in the Matcha console — use it for errors/alerts
- `gcinfo()` returns KB used — call before/after large operations to track memory pressure
- String metatable extensions persist for the entire session — add utility methods once at the top
- No `RunService:IsClient()` / `IsServer()` — these crash. Events only.
- No `Instance.new` — cannot create new Roblox Instances from Matcha
- `Enum` is severely stripped — only `Enum.KeyCode` is available

