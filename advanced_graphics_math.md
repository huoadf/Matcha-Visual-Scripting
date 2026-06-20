# Advanced Graphics & Drawing Mathematics Guide

This guide covers the core mathematical principles and implementations required to render advanced screen-space visuals using the raw Roblox `Drawing` API.

---

## 1. 3D Bounding Box Projection (Box ESP)

To draw a 2D bounding box or corner brackets around a 3D object (like a player character), you must project the 3D bounds of the object onto the 2D screen.

### Concept
A 3D bounding box is defined by 8 corner vertices. By offseting the object's center position (`CFrame`) by its half-sizes along the Right, Up, and Back vectors, we can calculate these 8 points in 3D space, project them using `WorldToScreen`, and draw lines connecting them.

### Lua Implementation
```lua
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera

-- Index mapping for drawing the 12 edges of a 3D box
local BoxEdges = {
    {1, 2}, {3, 4}, {1, 3}, {2, 4}, -- Bottom face
    {5, 6}, {7, 8}, {5, 7}, {6, 8}, -- Top face
    {1, 5}, {2, 6}, {3, 7}, {4, 8}  -- Vertical support edges
}

-- Calculate 8 corners of a part in world space
local function GetCorners3D(cf, size)
    local dx, dy, dz = size.X / 2, size.Y / 2, size.Z / 2
    
    -- Extract direction vectors from the CFrame
    local right = cf.RightVector * dx
    local up = cf.UpVector * dy
    local back = cf.LookVector * -dz -- Back vector is negative LookVector
    
    return {
        cf.Position - right + up + back,
        cf.Position + right + up + back,
        cf.Position - right - up + back,
        cf.Position + right - up + back,
        cf.Position - right + up - back,
        cf.Position + right + up - back,
        cf.Position - right - up - back,
        cf.Position + right - up - back
    }
end

-- Helper to project world points to screen coordinates
local function WorldToScreen(pos3d)
    local p2d, onScreen = Camera:WorldToScreenPoint(pos3d)
    return Vector2.new(p2d.X, p2d.Y), onScreen
end

-- Render function (assumes lines are pre-allocated in an object pool)
local function RenderBox(part, linesPool)
    local corners = GetCorners3D(part.CFrame, part.Size)
    local screenPoints = {}
    local allOnScreen = true
    
    for i = 1, 8 do
        local p2d, onScreen = WorldToScreen(corners[i])
        if not onScreen then
            allOnScreen = false
            break
        end
        screenPoints[i] = p2d
    end
    
    if allOnScreen then
        for i, edge in ipairs(BoxEdges) do
            local line = linesPool[i]
            line.From = screenPoints[edge[1]]
            line.To = screenPoints[edge[2]]
            line.Visible = true
        end
    else
        for i = 1, 12 do
            linesPool[i].Visible = false
        end
    end
end
```

---

## 2. Parabolic Trajectories (Arc Projectile Tracers)

Predicting where gravity-influenced projectiles (like grenade throws, arrows, or falling objects) will travel requires plotting a parabolic arc over time.

### The Physics Equation
The position $P(t)$ of a projectile at time $t$ under constant gravity $g$ is:
$$P(t) = P_0 + V_0 \cdot t + \frac{1}{2} \cdot g \cdot t^2$$

Where:
*   $P_0$ is the starting position (`Vector3`).
*   $V_0$ is the initial velocity (`Vector3`).
*   $g$ is the gravity vector (`Vector3`, usually `Vector3.new(0, -workspace.Gravity, 0)`).
*   $t$ is elapsed time in seconds.

### Lua Implementation
```lua
local Workspace = game:GetService("Workspace")

-- Calculate trajectory points
local function GetTrajectoryPoints(startPos, startVel, gravityForce, duration, segments)
    local points = {}
    local timeStep = duration / segments
    
    for i = 0, segments do
        local t = i * timeStep
        -- P(t) = P0 + V0*t + 0.5*g*t^2
        local pos = startPos + (startVel * t) + (0.5 * gravityForce * (t * t))
        table.insert(points, pos)
    end
    
    return points
end

-- Render the arc path (assumes lines are pre-allocated)
local function RenderArc(startPos, startVel, gravityVal, arcLines)
    local gravityForce = Vector3.new(0, -gravityVal, 0)
    local points = GetTrajectoryPoints(startPos, startVel, gravityForce, 2.0, #arcLines)
    
    for i = 1, #points - 1 do
        local line = arcLines[i]
        local p1_2d, p1_on = WorldToScreen(points[i])
        local p2_2d, p2_on = WorldToScreen(points[i+1])
        
        if p1_on and p2_on then
            line.From = p1_2d
            line.To = p2_2d
            line.Visible = true
        else
            line.Visible = false
        end
    end
end
```

---

## 3. Smooth Interp (Lerp) and Easing Animations

Adding smooth transitions to UI panels or drawing indicators (instead of linear jumping) makes visuals feel premium.

### Easing Functions
Linear interpolation (`a + (b - a) * t`) can be modified by passing the progress variable `t` (0 to 1) through easing curves.

```lua
-- Cubic Ease-Out (Fast start, slow finish)
local function EaseOutCubic(t)
    return 1 - math.pow(1 - t, 3)
end

-- Elastic Ease-Out (Bounce effect)
local function EaseOutElastic(t)
    local c4 = (2 * math.pi) / 3
    if t == 0 then return 0 end
    if t == 1 then return 1 end
    return math.pow(2, -10 * t) * math.sin((t * 10 - 0.75) * c4) + 1
end
```

### Application: Smooth Hover Scale
To animate a button growing in size when hovered:

```lua
local btn = {
    Size = Vector2.new(100, 40),
    Scale = 1.0,
    TargetScale = 1.0,
    Hovering = false
}

-- Inside a frame rendering update connection:
local function UpdateButtonAnimation(dt)
    btn.TargetScale = btn.Hovering and 1.15 or 1.0
    
    -- Smoothly interpolate current scale to target scale using a frame-rate independent factor
    local lerpFactor = 1 - math.exp(-15 * dt) -- Adjust 15 for speed
    btn.Scale = btn.Scale + (btn.TargetScale - btn.Scale) * lerpFactor
    
    -- Update visual dimensions
    local animatedSize = btn.Size * btn.Scale
    -- Apply animatedSize to your drawing square object...
end
```
