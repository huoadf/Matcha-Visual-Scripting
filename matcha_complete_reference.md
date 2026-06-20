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

