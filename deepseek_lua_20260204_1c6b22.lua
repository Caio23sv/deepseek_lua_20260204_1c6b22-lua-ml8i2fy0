--// CAI HUB UI - VERSÃO FINAL LARANJA (PERSISTÊNCIA TOTAL)
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

pcall(function() CoreGui.CAI_HUB:Destroy() end)

-- =============================================================
-- [ TABELA DE SCRIPTS - 13 FUNÇÕES ]
-- =============================================================
local Scripts = {
    ["GOOD Mod"]      = { On = function() end, Off = function() end },
    ["ANTE FLING"]    = { On = function() end, Off = function() end },
    ["Raio-X"]        = { On = function() end, Off = function() end },
    ["Speed Boost"]   = { On = function() end, Off = function() end },
    ["Infinite Jump"] = { On = function() end, Off = function() end },
    ["No Clip"]       = { On = function() end, Off = function() end },
    ["Fly"]           = { On = function() end, Off = function() end },
    ["Fly Car"]       = { On = function() end, Off = function() end },
    ["Áurea"]         = { On = function() end, Off = function() end },
    ["Invisível"]     = { On = function() end, Off = function() end },
    ["Full Bright"]   = { On = function() end, Off = function() end },
    ["Touch FLING"]   = { On = function() end, Off = function() end },
}

-- =============================================================
-- [ VARIÁVEIS GLOBAIS ]
-- =============================================================
local LocalPlayer = Players.LocalPlayer
local CurrentCamera = Workspace.CurrentCamera
getgenv().CAI_VALUE = 50  -- Valor padrão

-- =============================================================
-- [ FUNÇÃO GOD MODE INTEGRADA ]
-- =============================================================
local GodModeModule = {
    enabled = false,
    connections = {},
    savedStats = { saved = false },
    config = {
        MaxHealth = 100,
        RegenSpeed = 1,
        AntiKnockback = true
    },
    
    -- Salvar valores originais
    SaveOriginalStats = function(self, character)
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid and not self.savedStats.saved then
            self.savedStats.MaxHealth = humanoid.MaxHealth
            self.savedStats.Health = humanoid.Health
            self.savedStats.saved = true
            print("[GOOD Mod] 💾 Valores salvos")
        end
    end,
    
    -- Restaurar valores originais
    RestoreOriginalStats = function(self, character)
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid and self.savedStats.saved then
            humanoid.MaxHealth = self.savedStats.MaxHealth
            humanoid.Health = self.savedStats.Health
            self.savedStats.saved = false
            print("[GOOD Mod] 🔄 Valores restaurados")
        end
    end,
    
    -- Manter HP máximo
    KeepMaxHealth = function(self, character)
        if not self.enabled then return end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid then return end
        if humanoid.Health < humanoid.MaxHealth then
            humanoid.Health = humanoid.MaxHealth
        end
    end,
    
    -- Anti-Knockback
    AntiKnockback = function(self, character)
        if not self.enabled then return end
        if not self.config.AntiKnockback then return end
        
        local hrp = character:FindFirstChild("HumanoidRootPart")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not hrp or not humanoid then return end
        
        local isJumping = humanoid:GetState() == Enum.HumanoidStateType.Jumping or 
                         humanoid:GetState() == Enum.HumanoidStateType.Freefall
        if not isJumping then
            local velocity = hrp.AssemblyLinearVelocity
            if velocity.Magnitude > 60 then
                hrp.AssemblyLinearVelocity = Vector3.new(
                    math.clamp(velocity.X, -30, 30),
                    velocity.Y,
                    math.clamp(velocity.Z, -30, 30)
                )
            end
        end
    end,
    
    -- Remover efeitos de fogo/fumaça
    RemoveFireSmoke = function(self, character)
        if not self.enabled then return end
        for _, obj in ipairs(character:GetDescendants()) do
            if obj:IsA("Fire") or obj:IsA("Smoke") then
                obj:Destroy()
            end
        end
    end,
    
    -- Anti-Void
    AntiVoid = function(self, character)
        if not self.enabled then return end
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        if hrp.Position.Y < -100 then
            hrp.CFrame = CFrame.new(0, 50, 0)
            print("[GOOD Mod] 🚁 Salvo do void!")
        end
    end,
    
    -- Proteção contra morte
    SetupDeathProtection = function(self, character)
        if not self.enabled then return end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid then return end
        
        self.connections.HealthChanged = humanoid.HealthChanged:Connect(function(health)
            if not self.enabled then
                if self.connections.HealthChanged then
                    self.connections.HealthChanged:Disconnect()
                end
                return
            end
            
            if health <= 0 then
                humanoid.Health = humanoid.MaxHealth
                print("[GOOD Mod] 🛡️ Bloqueou morte!")
            end
            
            if health < humanoid.MaxHealth * 0.3 then
                humanoid.Health = humanoid.MaxHealth
            end
        end)
        
        self.connections.Died = humanoid.Died:Connect(function()
            if not self.enabled then
                if self.connections.Died then
                    self.connections.Died:Disconnect()
                end
                return
            end
            
            task.wait(0.1)
            if humanoid.Health <= 0 then
                humanoid.Health = humanoid.MaxHealth
                print("[GOOD Mod] 💚 Revivido!")
            end
        end)
    end,
    
    -- Regeneração automática
    SetupRegeneration = function(self, character)
        if not self.enabled then return end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid then return end
        
        self.connections.RegenLoop = RunService.Heartbeat:Connect(function(dt)
            if not self.enabled then
                if self.connections.RegenLoop then
                    self.connections.RegenLoop:Disconnect()
                end
                return
            end
            
            if humanoid.Health < humanoid.MaxHealth then
                local regenAmount = self.config.RegenSpeed * dt
                humanoid.Health = math.min(humanoid.Health + regenAmount, humanoid.MaxHealth)
            end
        end)
    end,
    
    -- Configurar proteções no personagem
    SetupCharacterProtections = function(self, character)
        if not character then return end
        if not self.enabled then return end
        
        if not character:FindFirstChildOfClass("Humanoid") then
            character:WaitForChild("Humanoid", 5)
        end
        
        if not character:FindFirstChild("HumanoidRootPart") then
            character:WaitForChild("HumanoidRootPart", 5)
        end
        
        self:SaveOriginalStats(character)
        self:SetupDeathProtection(character)
        self:SetupRegeneration(character)
        
        print("[GOOD Mod] 🛡️ Proteções ativadas!")
    end,
    
    -- Loop principal
    StartMainLoop = function(self)
        self.connections.MainLoop = RunService.Heartbeat:Connect(function()
            if not self.enabled then
                if self.connections.MainLoop then
                    self.connections.MainLoop:Disconnect()
                end
                return
            end
            
            if not LocalPlayer.Character then return end
            local character = LocalPlayer.Character
            
            self:KeepMaxHealth(character)
            self:AntiKnockback(character)
            self:RemoveFireSmoke(character)
            self:AntiVoid(character)
        end)
    end,
    
    -- Limpar conexões
    CleanupConnections = function(self)
        for name, connection in pairs(self.connections) do
            if connection and connection.Connected then
                connection:Disconnect()
            end
        end
        self.connections = {}
    end,
    
    -- Ativar God Mode
    EnableGodMode = function(self)
        if self.enabled then return end
        
        self.enabled = true
        print("━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        print("[GOOD Mod] ✅ GOD MODE ATIVADO!")
        print("━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        print("[GOOD Mod] 🛡️ Proteções:")
        print("  ✅ HP sempre máximo")
        print("  ✅ Anti Knockback")
        print("  ✅ Anti Morte")
        print("  ✅ Regeneração Auto")
        print("  ✅ Anti Void")
        print("━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        
        if LocalPlayer.Character then
            self:SetupCharacterProtections(LocalPlayer.Character)
        end
        
        self.connections.CharacterAdded = LocalPlayer.CharacterAdded:Connect(function(character)
            if not self.enabled then
                if self.connections.CharacterAdded then
                    self.connections.CharacterAdded:Disconnect()
                end
                return
            end
            
            task.wait(0.5)
            self:SetupCharacterProtections(character)
        end)
        
        self:StartMainLoop()
        print("[GOOD Mod] 💚 Você é IMORTAL!")
    end,
    
    -- Desativar God Mode
    DisableGodMode = function(self)
        if not self.enabled then return end
        
        self.enabled = false
        print("━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        print("[GOOD Mod] ❌ GOD MODE DESATIVADO!")
        print("━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        
        self:CleanupConnections()
        
        if LocalPlayer.Character then
            self:RestoreOriginalStats(LocalPlayer.Character)
        end
        
        print("[GOOD Mod] ⚠️ Valores restaurados")
        print("━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    end,
    
    -- Inicializar
    Initialize = function(self)
        print("[GOOD Mod] 🔄 Módulo carregado (sem auto-ativação)")
    end
}

-- Inicializar o módulo
GodModeModule:Initialize()

-- Adicionar ao toggle do CAI HUB
Scripts["GOOD Mod"] = {
    On = function()
        GodModeModule:EnableGodMode()
    end,
    
    Off = function()
        GodModeModule:DisableGodMode()
    end
}

-- =============================================================
-- [ FUNÇÃO ANTI-FLING INTEGRADA ]
-- =============================================================
local AntiFlingModule = {
    antiFlingEnabled = false,
    MAX_VEL = 50, -- Limite horizontal aceitável
    connections = {},
    
    -- Loop principal de proteção
    EnableAntiFling = function(self)
        if self.antiFlingEnabled then return end
        
        print("[ANTI-FLING] 🛡️ Iniciando proteção...")
        self.antiFlingEnabled = true
        
        self.connections.heartbeat = RunService.Heartbeat:Connect(function()
            if not self.antiFlingEnabled then return end
            
            local char = LocalPlayer.Character
            if not char then return end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            
            pcall(function()
                -- Bloqueia qualquer velocidade horizontal externa
                if math.abs(hrp.Velocity.X) > self.MAX_VEL or math.abs(hrp.Velocity.Z) > self.MAX_VEL then
                    hrp.Velocity = Vector3.new(0, hrp.Velocity.Y, 0)
                end
                
                if math.abs(hrp.AssemblyLinearVelocity.X) > self.MAX_VEL or math.abs(hrp.AssemblyLinearVelocity.Z) > self.MAX_VEL then
                    hrp.AssemblyLinearVelocity = Vector3.new(0, hrp.AssemblyLinearVelocity.Y, 0)
                end
                
                -- Remove qualquer força externa aplicada
                for _, obj in pairs(hrp:GetChildren()) do
                    if obj:IsA("BodyVelocity") or obj:IsA("VectorForce") or obj:IsA("BodyForce") then
                        obj:Destroy()
                    end
                end
                
                -- Mantém posição horizontal estável
                local pos = hrp.Position
                hrp.CFrame = CFrame.new(pos.X, hrp.Position.Y, pos.Z)
            end)
        end)
        
        print("[ANTI-FLING] ✅ Proteção ativada!")
        print("[ANTI-FLING] 🛡️ Limite de velocidade: " .. self.MAX_VEL)
    end,
    
    -- Desativar ANTI-FLING
    DisableAntiFling = function(self)
        if not self.antiFlingEnabled then return end
        
        print("[ANTI-FLING] 🔄 Desativando proteção...")
        
        self.antiFlingEnabled = false
        
        -- Desconecta o loop
        for _, connection in pairs(self.connections) do
            if connection and connection.Connected then
                connection:Disconnect()
            end
        end
        
        self.connections = {}
        
        print("[ANTI-FLING] ✅ Proteção desativada!")
    end,
    
    -- Função extra para ajustar o limite
    SetMaxVelocity = function(self, newMax)
        self.MAX_VEL = newMax
        print("[ANTI-FLING] ⚙️ Novo limite de velocidade: " .. newMax)
    end,
    
    -- Inicializar
    Initialize = function(self)
        print("[ANTI-FLING] 🔄 Módulo carregado (sem auto-ativação)")
    end
}

-- Inicializar o módulo
AntiFlingModule:Initialize()

-- Adicionar ao toggle do CAI HUB
Scripts["ANTE FLING"] = {
    On = function()
        AntiFlingModule:EnableAntiFling()
    end,
    
    Off = function()
        AntiFlingModule:DisableAntiFling()
    end
}

-- =============================================================
-- [ FUNÇÃO TOUCH FLING INTEGRADA ]
-- =============================================================
local TouchFlingModule = {
    flingEnabled = false,
    connections = {},
    hiddenfling = false,
    ownFlingActive = false,
    movel = 0.1,
    FLING_DISTANCE = 10,
    
    -- Função principal de fling
    flingLoop = function(self)
        self.ownFlingActive = true
        
        while self.hiddenfling and self.flingEnabled do
            RunService.Heartbeat:Wait()
            
            pcall(function()
                local char = LocalPlayer.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    local hrp = char.HumanoidRootPart
                    local vel = hrp.Velocity
                    -- Horizontal forte, vertical pequena
                    local horizontalForce = Vector3.new(vel.X * 20000, 0, vel.Z * 20000)
                    local verticalForce = Vector3.new(0, 5, 0) -- apenas um pulinho pequeno
                    hrp.Velocity = horizontalForce + verticalForce
                    RunService.RenderStepped:Wait()
                    hrp.Velocity = vel
                    RunService.Stepped:Wait()
                    hrp.Velocity = vel + Vector3.new(0, self.movel, 0)
                    self.movel = -self.movel
                end
            end)
        end
        
        self.ownFlingActive = false
    end,
    
    -- Ativar Touch Fling
    EnableFling = function(self)
        if self.flingEnabled then return end
        
        print("[TOUCH FLING] 🚀 Iniciando Touch Fling...")
        self.flingEnabled = true
        
        -- Loop de detecção de proximidade
        self.connections.heartbeat = RunService.Heartbeat:Connect(function()
            if not self.flingEnabled then return end
            
            pcall(function()
                local lpChar = LocalPlayer.Character
                if not lpChar or not lpChar:FindFirstChild("HumanoidRootPart") then return end
                local hrp = lpChar.HumanoidRootPart
                local near = false
                for _, player in pairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                        local targetHRP = player.Character.HumanoidRootPart
                        if (hrp.Position - targetHRP.Position).Magnitude <= self.FLING_DISTANCE then
                            near = true
                            break
                        end
                    end
                end
                if near and not self.hiddenfling then
                    self.hiddenfling = true
                    coroutine.wrap(function() self:flingLoop() end)()
                elseif not near and self.hiddenfling then
                    self.hiddenfling = false
                end
            end)
        end)
        
        print("[TOUCH FLING] ✅ Ativado!")
        print("[TOUCH FLING] 💡 Distância de ativação: " .. self.FLING_DISTANCE .. " studs")
    end,
    
    -- Desativar Touch Fling
    DisableFling = function(self)
        if not self.flingEnabled then return end
        
        print("[TOUCH FLING] 🔄 Desativando...")
        
        self.flingEnabled = false
        self.hiddenfling = false
        
        -- Desconecta eventos
        for _, connection in pairs(self.connections) do
            if connection and connection.Connected then
                connection:Disconnect()
            end
        end
        
        -- Aguarda fling terminar
        local timeout = 0
        while self.ownFlingActive and timeout < 50 do
            task.wait(0.1)
            timeout = timeout + 1
        end
        
        -- Reseta velocidades
        pcall(function()
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local hrp = char.HumanoidRootPart
                hrp.Velocity = Vector3.new(0, 0, 0)
                hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            end
        end)
        
        self.connections = {}
        
        print("[TOUCH FLING] ✅ Desativado!")
    end,
    
    -- Função extra para ajustar distância
    SetDistance = function(self, newDistance)
        self.FLING_DISTANCE = newDistance
        print("[TOUCH FLING] 📏 Nova distância: " .. newDistance .. " studs")
    end,
    
    -- Inicializar
    Initialize = function(self)
        print("[TOUCH FLING] 🔄 Módulo carregado (sem auto-ativação)")
    end
}

-- Inicializar o módulo
TouchFlingModule:Initialize()

-- Adicionar ao toggle do CAI HUB
Scripts["Touch FLING"] = {
    On = function()
        TouchFlingModule:EnableFling()
    end,
    
    Off = function()
        TouchFlingModule:DisableFling()
    end
}

-- =============================================================
-- [ FUNÇÃO FLY INTEGRADA - SEM AUTO-ATIVAÇÃO ]
-- =============================================================
local FlyModule = {
    isActive = false,
    config = {
        applyVel = true,
        applyRot = true,
        platstand = true,
        applyCFRot = true,
        useBody = false,
        useAnims = true,
        flyAnimR6 = 130025294780390,
        flyAnimR15 = 121812367375506
    },
    connections = {},
    att = nil,
    LV = nil,
    AV = nil,
    FlyTrack = nil,
    char = nil,
    hum = nil,
    root = nil,
    
    -- ================= CRIAR FÍSICA =================
    CreatePhysics = function(self)
        pcall(function()
            if self.att then self.att:Destroy() end
            if self.LV then self.LV:Destroy() end
            if self.AV then self.AV:Destroy() end
        end)
        
        if not self.root then return end
        
        if self.config.useBody then
            self.LV = Instance.new("BodyVelocity", self.root)
            self.LV.MaxForce = Vector3.zero
            self.LV.Velocity = Vector3.zero
            
            self.AV = Instance.new("BodyAngularVelocity", self.root)
            self.AV.MaxTorque = Vector3.zero
            self.AV.AngularVelocity = Vector3.zero
        else
            self.att = Instance.new("Attachment", self.root)
            self.att.Name = "CAI_FlyAttachment"
            
            self.LV = Instance.new("LinearVelocity", self.root)
            self.LV.Name = "CAI_LinearVelocity"
            self.LV.Attachment0 = self.att
            self.LV.ForceLimitMode = Enum.ForceLimitMode.Magnitude
            self.LV.MaxForce = 0
            self.LV.VectorVelocity = Vector3.zero
            self.LV.RelativeTo = Enum.ActuatorRelativeTo.World
            
            self.AV = Instance.new("AngularVelocity", self.root)
            self.AV.Name = "CAI_AngularVelocity"
            self.AV.Attachment0 = self.att
            self.AV.MaxTorque = 0
            self.AV.AngularVelocity = Vector3.zero
            self.AV.RelativeTo = Enum.ActuatorRelativeTo.World
        end
    end,
    
    -- ================= ANIMAÇÃO =================
    PlayFlyAnimation = function(self)
        pcall(function()
            if self.FlyTrack then 
                self.FyTrack:Stop() 
                self.FlyTrack:Destroy()
                self.FlyTrack = nil
            end
            
            if not self.config.useAnims or not self.hum then return end
            
            local anim = Instance.new("Animation")
            anim.AnimationId = "rbxassetid://" .. (self.hum.RigType == Enum.HumanoidRigType.R6 and self.config.flyAnimR6 or self.config.flyAnimR15)
            self.FlyTrack = self.hum:LoadAnimation(anim)
            self.FlyTrack.Priority = Enum.AnimationPriority.Action4
            self.FlyTrack.Looped = true
            self.FlyTrack:Play()
        end)
    end,
    
    StopFlyAnimation = function(self)
        pcall(function()
            if self.FlyTrack then
                self.FlyTrack:Stop()
                self.FlyTrack:Destroy()
                self.FlyTrack = nil
            end
        end)
    end,
    
    -- ================= ATIVAR FLY =================
    EnableFly = function(self)
        if self.isActive then return end
        
        -- Atualizar personagem atual
        self.char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        self.hum = self.char:WaitForChild("Humanoid")
        self.root = self.char:WaitForChild("HumanoidRootPart")
        
        self:CreatePhysics()
        
        if not self.LV or not self.AV then 
            warn("[Fly] ✗ Falha ao criar física!")
            return 
        end
        
        -- Ativa a física
        if self.config.useBody then
            self.LV.MaxForce = Vector3.new(1,1,1) * math.huge
            self.AV.MaxTorque = Vector3.new(1,1,1) * math.huge
        else
            self.LV.MaxForce = math.huge
            self.AV.MaxTorque = math.huge
        end
        
        self:PlayFlyAnimation()
        self.isActive = true
        
        -- Conectar Heartbeat
        self.connections.heartbeat = RunService.Heartbeat:Connect(function(dt)
            if not self.isActive or not self.root or not self.hum or not self.LV or not self.AV then 
                return 
            end
            
            -- PlatformStand
            if self.config.platstand then
                self.hum.PlatformStand = true
            end
            
            local camCF = CurrentCamera.CFrame
            local move = self.hum.MoveDirection
            local moveVec = Vector3.zero
            
            -- Lógica de movimento original
            if move.Magnitude > 0 then
                -- Direção baseada na câmera
                local direction = (camCF.LookVector * move.Z * -1) + (camCF.RightVector * move.X)
                moveVec = move
                
                -- Movimento vertical baseado na inclinação da câmera
                if math.abs(camCF.LookVector.Y) > 0.1 then
                    local verticalMove = camCF.LookVector * (move.Z > 0 and 1 or 0)
                    moveVec = (move + Vector3.new(0, camCF.LookVector.Y * 1.5, 0)).Unit
                end
            end
            
            -- Movimento
            local currentVel = getgenv().CAI_VALUE or 50
            
            if move.Magnitude > 0 then
                if self.config.applyVel then
                    if self.config.useBody then
                        self.LV.Velocity = moveVec * currentVel
                    else
                        self.LV.VectorVelocity = moveVec * currentVel
                    end
                else
                    if self.config.useBody then 
                        self.LV.Velocity = Vector3.zero 
                    else 
                        self.LV.VectorVelocity = Vector3.zero 
                    end
                    self.root.CFrame = CFrame.new(self.root.Position + moveVec * currentVel * dt) * (self.root.CFrame - self.root.Position)
                end
            else
                -- Para quando não há input
                if self.config.useBody then
                    self.LV.Velocity = Vector3.zero
                else
                    self.LV.VectorVelocity = Vector3.zero
                end
            end
            
            -- Rotação
            if self.config.applyRot then
                if self.config.useBody then
                    self.AV.MaxTorque = Vector3.new(1,1,1) * math.huge
                    self.AV.AngularVelocity = Vector3.zero
                else
                    self.AV.MaxTorque = math.huge
                    self.AV.AngularVelocity = Vector3.zero
                end
            end
            
            if self.config.applyCFRot then
                -- Faz o personagem olhar para onde a câmera aponta
                self.root.CFrame = CFrame.new(self.root.Position, self.root.Position + camCF.LookVector)
            end
        end)
        
        -- Conectar mudança de personagem
        self.connections.charAdded = LocalPlayer.CharacterAdded:Connect(function(newChar)
            if self.isActive then
                self:DisableFly()
                task.wait(0.5)
                
                -- Atualizar referências
                self.char = newChar
                self.hum = newChar:WaitForChild("Humanoid")
                self.root = newChar:WaitForChild("HumanoidRootPart")
                
                task.wait(0.3)
                self:EnableFly()
            end
        end)
        
        print("[Fly] ✅ Ativado! Velocidade:", getgenv().CAI_VALUE)
    end,
    
    -- ================= DESATIVAR FLY =================
    DisableFly = function(self)
        if not self.isActive then return end
        
        self.isActive = false
        
        self:StopFlyAnimation()
        
        -- Desconectar conexões
        for _, conn in pairs(self.connections) do
            if conn then
                conn:Disconnect()
            end
        end
        self.connections = {}
        
        -- Limpar física
        pcall(function()
            if self.att then self.att:Destroy() end
            if self.LV then self.LV:Destroy() end
            if self.AV then self.AV:Destroy() end
        end)
        
        if self.hum then
            self.hum.PlatformStand = false
        end
        
        print("[Fly] ❌ Desativado")
    end,
    
    -- ================= INICIALIZAR =================
    Initialize = function(self)
        print("[Fly] 🔄 Sistema carregado (sem auto-ativação)")
    end
}

-- Inicializar o módulo
FlyModule:Initialize()

-- Adicionar ao toggle do CAI HUB
Scripts["Fly"] = {
    On = function()
        FlyModule:EnableFly()
    end,
    
    Off = function()
        FlyModule:DisableFly()
    end
}

-- =============================================================
-- [ FUNÇÃO INVISIBILIDADE SEM GUI - SÓ TOGGLE ]
-- =============================================================
local InvisibilityModule = {
    invisOn = false,
    charAddedConnection = nil,
    currentSeat = nil,
    invis_transparency = 0.75,
    voidLevelYThreshold = -50,
    
    -- ================= TRANSPARÊNCIA =================
    setCharacterTransparency = function(self, transparency)
        pcall(function()
            local character = LocalPlayer.Character
            if character then
                for _, part in pairs(character:GetDescendants()) do
                    if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                        part.Transparency = transparency
                    end
                end
            end
        end)
    end,
    
    -- ================= CLEANUP =================
    ForceCleanup = function(self)
        pcall(function()
            if self.currentSeat and self.currentSeat.Parent then
                self.currentSeat:Destroy()
            end
            self.currentSeat = nil
            
            for _, obj in pairs(Workspace:GetChildren()) do
                if obj.Name == "CAI_InvisChair" then
                    obj:Destroy()
                end
            end
            
            self:setCharacterTransparency(0)
            
            local character = LocalPlayer.Character
            if character then
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                if humanoid then
                    humanoid.Sit = false
                    humanoid:ChangeState(Enum.HumanoidStateType.Running)
                end
            end
        end)
    end,
    
    -- ================= ATIVAR =================
    EnableInvis = function(self)
        if self.invisOn then return end
        self.invisOn = true
        
        self:ForceCleanup()
        
        local character = LocalPlayer.Character
        if not character then return end
        
        local hrp = character:FindFirstChild("HumanoidRootPart")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not hrp or not humanoid then return end
        
        local savedPos = hrp.CFrame
        self:setCharacterTransparency(self.invis_transparency)
        task.wait(0.05)
        
        local camera = Workspace.CurrentCamera
        local oldCameraType = camera.CameraType
        local oldCameraCFrame = camera.CFrame
        
        camera.CameraType = Enum.CameraType.Scriptable
        camera.CFrame = oldCameraCFrame
        
        local underMapPos = Vector3.new(hrp.Position.X, -30, hrp.Position.Z)
        character:MoveTo(underMapPos)
        task.wait(0.12)
        
        if hrp.Position.Y < self.voidLevelYThreshold then
            hrp.CFrame = savedPos
            self.invisOn = false
            self:setCharacterTransparency(0)
            camera.CameraType = oldCameraType
            return
        end
        
        local Seat = Instance.new("Seat")
        Seat.Name = "CAI_InvisChair"
        Seat.Size = Vector3.new(2, 0.2, 2)
        Seat.Transparency = 1
        Seat.CanCollide = false
        Seat.Anchored = false
        Seat.Parent = Workspace
        Seat.CFrame = hrp.CFrame
        self.currentSeat = Seat
        
        local torso = character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso")
        if not torso then
            self:ForceCleanup()
            self.invisOn = false
            camera.CameraType = oldCameraType
            return
        end
        
        local Weld = Instance.new("Weld")
        Weld.Part0 = Seat
        Weld.Part1 = torso
        Weld.Parent = Seat
        
        task.wait(0.05)
        Seat.CFrame = savedPos
        task.wait(0.03)
        
        humanoid:ChangeState(Enum.HumanoidStateType.Seated)
        camera.CameraType = oldCameraType
        
        print("[Invisível] ✅ Ativado - Você está invisível!")
    end,
    
    -- ================= DESATIVAR =================
    DisableInvis = function(self)
        if not self.invisOn then return end
        self.invisOn = false
        self:ForceCleanup()
        print("[Invisível] ❌ Desativado - Você está visível novamente!")
    end,
    
    -- ================= INICIALIZAR =================
    Initialize = function(self)
        print("[Invisível] 🔄 Script carregado (sem GUI)")
        
        -- Conectar evento de mudança de personagem
        self.charAddedConnection = LocalPlayer.CharacterAdded:Connect(function(newChar)
            self.invisOn = false
            self:ForceCleanup()
        end)
    end
}

-- Inicializar o módulo
InvisibilityModule:Initialize()

-- Adicionar ao toggle do CAI HUB
Scripts["Invisível"] = {
    On = function()
        InvisibilityModule:EnableInvis()
    end,
    
    Off = function()
        InvisibilityModule:DisableInvis()
    end
}

-- =============================================================
-- [ FUNÇÃO RAIOS-X CORRIGIDA ]
-- =============================================================
local XrayModule = {
    xrayEnabled = false,
    originalTransparencies = {},
    connections = {},
    excludedParts = {}
}

-- Função para verificar se uma parte deve ser excluída
local function shouldExclude(part)
    -- Não tornar transparente: céu, terreno, spawns, baseplate
    if part:IsA("Terrain") then return true end
    if part.Name == "Baseplate" then return true end
    if part.Name == "Base" then return true end
    if part.Parent and part.Parent.Name == "Camera" then return true end
    
    -- Não tornar transparente partes de jogadores
    for _, player in pairs(Players:GetPlayers()) do
        if player.Character and part:IsDescendantOf(player.Character) then
            return true
        end
    end
    
    return false
end

-- Função para aplicar X-Ray em uma parte
local function applyXRay(part)
    if not part:IsA("BasePart") then return end
    if shouldExclude(part) then return end
    
    -- Salva transparência original
    if not XrayModule.originalTransparencies[part] then
        XrayModule.originalTransparencies[part] = part.Transparency
    end
    
    -- Aplica transparência
    part.Transparency = 0.7
    
    -- Se tiver TextureID ou Decal, também deixa transparente
    for _, child in pairs(part:GetChildren()) do
        if child:IsA("Decal") or child:IsA("Texture") then
            if not XrayModule.originalTransparencies[child] then
                XrayModule.originalTransparencies[child] = child.Transparency
            end
            child.Transparency = 0.7
        end
    end
end

-- Função para remover X-Ray de uma parte
local function removeXRay(part)
    if not part:IsA("BasePart") then return end
    
    -- Restaura transparência original
    if XrayModule.originalTransparencies[part] then
        part.Transparency = XrayModule.originalTransparencies[part]
        XrayModule.originalTransparencies[part] = nil
    end
    
    -- Restaura Decals/Textures
    for _, child in pairs(part:GetChildren()) do
        if child:IsA("Decal") or child:IsA("Texture") then
            if XrayModule.originalTransparencies[child] then
                child.Transparency = XrayModule.originalTransparencies[child]
                XrayModule.originalTransparencies[child] = nil
            end
        end
    end
end

-- Aplica X-Ray em tudo que existe
local function applyXRayToAll()
    for _, obj in pairs(Workspace:GetDescendants()) do
        if XrayModule.xrayEnabled and obj:IsA("BasePart") then
            applyXRay(obj)
        end
    end
end

Scripts["Raio-X"] = {
    On = function()
        XrayModule.xrayEnabled = true
        print("[Raio-X] 🔍 Iniciando X-Ray...")
        
        -- Aplica X-Ray inicial
        applyXRayToAll()
        
        -- Monitora novos objetos adicionados
        XrayModule.connections.descendantAdded = Workspace.DescendantAdded:Connect(function(descendant)
            if not XrayModule.xrayEnabled then return end
            
            task.wait(0.1)
            
            if descendant:IsA("BasePart") then
                applyXRay(descendant)
            end
        end)
        
        -- Monitora quando jogadores entram
        XrayModule.connections.playerAdded = Players.PlayerAdded:Connect(function(player)
            player.CharacterAdded:Connect(function(character)
                task.wait(0.5)
                -- Garante que partes de personagens não fiquem transparentes
                for _, part in pairs(character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        removeXRay(part)
                    end
                end
            end)
        end)
        
        -- Monitora personagem local
        XrayModule.connections.characterAdded = LocalPlayer.CharacterAdded:Connect(function(character)
            task.wait(0.5)
            -- Garante que seu próprio personagem não fique transparente
            for _, part in pairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    removeXRay(part)
                end
            end
        end)
        
        print("[Raio-X] ✅ X-Ray ativado!")
        print("[Raio-X] 👁️ Paredes agora estão transparentes!")
    end,
    
    Off = function()
        print("[Raio-X] 🔄 Desativando X-Ray...")
        
        XrayModule.xrayEnabled = false
        
        -- Desconecta eventos
        for _, connection in pairs(XrayModule.connections) do
            if connection and connection.Connected then
                connection:Disconnect()
            end
        end
        
        -- Restaura todas as transparências
        for obj, originalTransparency in pairs(XrayModule.originalTransparencies) do
            pcall(function()
                if obj and obj.Parent then
                    obj.Transparency = originalTransparency
                end
            end)
        end
        
        -- Limpa a tabela
        XrayModule.originalTransparencies = {}
        XrayModule.connections = {}
        
        print("[Raio-X] ✅ X-Ray desativado e paredes restauradas!")
    end
}

-- =============================================================
-- [ MÓDULO ÁUREA ESP - BRANCO COM BORDAS PRETAS E NOME TRANSPARENTE ]
-- =============================================================
local AureaESP = {
    Enabled = false,
    ESPData = {},
    Connections = {},
    
    -- ================= CRIAÇÃO DO ÁUREA ESP =================
    CreateAurea = function(self, player)
        if self.ESPData[player] then return end
        if player == LocalPlayer then return end
        
        local character = player.Character
        if not character then
            player.CharacterAdded:Wait()
            character = player.Character
        end
        
        -- Criar Highlight (personagem BRANCO com borda PRETA)
        local highlight = Instance.new("Highlight")
        highlight.Name = "AUREA_Highlight"
        highlight.FillColor = Color3.fromRGB(255, 255, 255)  -- BRANCO PURO
        highlight.OutlineColor = Color3.fromRGB(0, 0, 0)      -- BORDA PRETA
        highlight.FillTransparency = 0.2                      -- 80% visível
        highlight.OutlineTransparency = 0                     -- Borda 100% visível
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Parent = character
        
        -- Criar Billboard para o NOME com fundo TRANSPARENTE
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "AUREA_Name"
        billboard.Size = UDim2.new(0, 200, 0, 40)
        billboard.StudsOffset = Vector3.new(0, 3.5, 0)  -- Acima da cabeça
        billboard.AlwaysOnTop = true
        billboard.Adornee = character:WaitForChild("Head", 5)
        billboard.Parent = CoreGui
        billboard.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        
        -- Label com o nome do jogador (FUNDO TRANSPARENTE)
        local nameLabel = Instance.new("TextLabel", billboard)
        nameLabel.Size = UDim2.new(1, 0, 1, 0)
        nameLabel.BackgroundTransparency = 1  -- FUNDO 100% TRANSPARENTE
        nameLabel.Text = player.Name
        nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)  -- Branco
        nameLabel.TextScaled = true
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 16
        nameLabel.TextStrokeTransparency = 0.3  -- Contorno sutil
        nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        nameLabel.TextXAlignment = Enum.TextXAlignment.Center
        
        -- Salvar referências
        self.ESPData[player] = {
            Highlight = highlight,
            Billboard = billboard,
            Character = character
        }
        
        -- Conectar eventos de mudança de personagem
        player.CharacterAdded:Connect(function(newChar)
            if self.ESPData[player] then
                self:RemoveAurea(player)
            end
            task.wait(1)
            if self.Enabled then
                self:CreateAurea(player)
            end
        end)
        
        print("[Áurea] ✅ Criado para: " .. player.Name)
    end,
    
    -- ================= REMOVER ÁUREA =================
    RemoveAurea = function(self, player)
        if self.ESPData[player] then
            if self.ESPData[player].Highlight then
                self.ESPData[player].Highlight:Destroy()
            end
            if self.ESPData[player].Billboard then
                self.ESPData[player].Billboard:Destroy()
            end
            self.ESPData[player] = nil
        end
    end,
    
    -- ================= ATIVAR ÁUREA =================
    EnableAurea = function(self)
        if self.Enabled then return end
        
        self.Enabled = true
        print("[Áurea] 🌟 ATIVANDO AURA BRANCA...")
        print("[Áurea] 👻 Todos os jogadores ficarão BRANCOS com bordas PRETAS!")
        print("[Áurea] 📝 Nomes visíveis com fundo transparente")
        
        -- Criar Áurea para todos os jogadores
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                task.spawn(function()
                    self:CreateAurea(player)
                end)
            end
        end
        
        -- Monitorar novos jogadores
        self.Connections.PlayerAdded = Players.PlayerAdded:Connect(function(player)
            task.wait(1)
            if self.Enabled and player ~= LocalPlayer then
                self:CreateAurea(player)
            end
        end)
        
        -- Monitorar jogadores saindo
        self.Connections.PlayerRemoving = Players.PlayerRemoving:Connect(function(player)
            self:RemoveAurea(player)
        end)
        
        print("[Áurea] ✅ ATIVADO!")
        print("[Áurea] 👤 Todos visíveis através das paredes!")
        print("[Áurea] ⚪ Cor: BRANCO PURO")
        print("[Áurea] ⚫ Borda: PRETA")
        print("[Áurea] 🎯 Nome: Fundo transparente")
    end,
    
    -- ================= DESATIVAR ÁUREA =================
    DisableAurea = function(self)
        if not self.Enabled then return end
        
        self.Enabled = false
        
        -- Remover todas as áureas
        for player, _ in pairs(self.ESPData) do
            self:RemoveAurea(player)
        end
        
        -- Desconectar conexões
        for name, connection in pairs(self.Connections) do
            if connection then
                connection:Disconnect()
            end
        end
        
        self.ESPData = {}
        self.Connections = {}
        
        print("[Áurea] ❌ DESATIVADO!")
        print("[Áurea] 👻 Aura branca removida de todos os jogadores")
    end
}

-- Adicionar ao toggle do CAI HUB
Scripts["Áurea"] = {
    On = function()
        AureaESP:EnableAurea()
    end,
    
    Off = function()
        AureaESP:DisableAurea()
    end
}

-- =============================================================
-- [ FUNÇÃO NO CLIP (ATRAVESSAR PAREDES) - BYPASS AVANÇADO ]
-- =============================================================
local NoClipEnabled = false
local NoClipConnection
local OriginalCollisions = {}

local function advancedNoClip()
    local character = LocalPlayer.Character
    if not character then return end
    
    local humanoid = character:FindFirstChild("Humanoid")
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    
    if not humanoid or not rootPart then return end
    
    for _, part in pairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            if not OriginalCollisions[part] then
                OriginalCollisions[part] = {
                    CanCollide = part.CanCollide,
                    CanQuery = part.CanQuery,
                    CollisionGroupId = part.CollisionGroupId
                }
            end
            part.CanCollide = false
            part.CanQuery = false
        end
    end
    
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then
        rootPart.Velocity = rootPart.CFrame.LookVector * 50
    elseif UserInputService:IsKeyDown(Enum.KeyCode.S) then
        rootPart.Velocity = -rootPart.CFrame.LookVector * 50
    elseif UserInputService:IsKeyDown(Enum.KeyCode.A) then
        rootPart.Velocity = -rootPart.CFrame.RightVector * 50
    elseif UserInputService:IsKeyDown(Enum.KeyCode.D) then
        rootPart.Velocity = rootPart.CFrame.RightVector * 50
    end
    
    for _, part in pairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.LocalTransparencyModifier = 0.3
        end
    end
end

local function restoreCollisions()
    for part, originalProps in pairs(OriginalCollisions) do
        if part.Parent then
            part.CanCollide = originalProps.CanCollide
            part.CanQuery = originalProps.CanQuery
            part.CollisionGroupId = originalProps.CollisionGroupId
            part.LocalTransparencyModifier = 0
        end
    end
    OriginalCollisions = {}
end

Scripts["No Clip"] = {
    On = function()
        NoClipEnabled = true
        
        NoClipConnection = RunService.Heartbeat:Connect(function()
            if NoClipEnabled then
                advancedNoClip()
            else
                NoClipConnection:Disconnect()
                restoreCollisions()
            end
        end)
        
        LocalPlayer.CharacterAdded:Connect(function()
            if NoClipEnabled then
                task.wait(2)
                OriginalCollisions = {}
            end
        end)
        
        print("[No Clip] ✅ Ativado - Bypass avançado ativo!")
    end,
    
    Off = function()
        NoClipEnabled = false
        if NoClipConnection then
            NoClipConnection:Disconnect()
        end
        restoreCollisions()
        print("[No Clip] ❌ Desativado")
    end
}

-- =============================================================
-- [ FUNÇÃO SPEED BOOST (VELOCIDADE) ]
-- =============================================================
local SpeedBoostEnabled = false
local OriginalWalkSpeed = 16
local SpeedConnection

local function applySpeedBoost()
    if not SpeedBoostEnabled then return end
    
    local character = LocalPlayer.Character
    if not character then return end
    
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    -- Salvar velocidade original
    if humanoid.WalkSpeed ~= getgenv().CAI_VALUE then
        OriginalWalkSpeed = humanoid.WalkSpeed
    end
    
    -- Aplicar nova velocidade (com limite máximo)
    local newSpeed = math.clamp(getgenv().CAI_VALUE or 16, 16, 500)
    humanoid.WalkSpeed = newSpeed
end

Scripts["Speed Boost"] = {
    On = function()
        SpeedBoostEnabled = true
        
        -- Aplicar velocidade inicial
        applySpeedBoost()
        
        -- Monitorar mudanças de personagem
        SpeedConnection = RunService.Heartbeat:Connect(function()
            if SpeedBoostEnabled then
                applySpeedBoost()
            else
                SpeedConnection:Disconnect()
            end
        end)
        
        -- Restaurar ao trocar de personagem
        LocalPlayer.CharacterAdded:Connect(function()
            if SpeedBoostEnabled then
                task.wait(2)
                applySpeedBoost()
            end
        end)
        
        print("[Speed Boost] ✅ Ativado - Velocidade: " .. (getgenv().CAI_VALUE or 16) .. " (Use o slider para ajustar)")
    end,
    
    Off = function()
        SpeedBoostEnabled = false
        
        if SpeedConnection then
            SpeedConnection:Disconnect()
        end
        
        -- Restaurar velocidade original
        local character = LocalPlayer.Character
        if character then
            local humanoid = character:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.WalkSpeed = OriginalWalkSpeed
            end
        end
        
        print("[Speed Boost] ❌ Desativado")
    end
}

-- =============================================================
-- [ FUNÇÃO INFINITE JUMP COM BYPASS AVANÇADO ]
-- =============================================================
local InfiniteJumpEnabled = false
local InfiniteJumpModule = {
    jumpEnabled = false,
    defaultJumpPower = 50,
    customJumpPower = getgenv().CAI_VALUE or 50,
    jumpCooldown = false,
    connections = {},
    protectionLevel = 0,
    
    -- Método 1: JumpPower direto (sem proteção)
    Method1 = function(self)
        local character = LocalPlayer.Character
        if not character then return end
        local humanoid = character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.JumpPower = self.customJumpPower
        end
    end,
    
    -- Método 2: Impulso vertical via Velocity (proteção média)
    Method2 = function(self)
        local character = LocalPlayer.Character
        if not character then return end
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if hrp and not self.jumpCooldown then
            self.jumpCooldown = true
            
            local jumpForce = self.customJumpPower * 1.5
            hrp.Velocity = Vector3.new(
                hrp.Velocity.X,
                jumpForce,
                hrp.Velocity.Z
            )
            
            task.wait(0.1)
            self.jumpCooldown = false
        end
    end,
    
    -- Método 3: Impulso via AssemblyLinearVelocity (proteção forte)
    Method3 = function(self)
        local character = LocalPlayer.Character
        if not character then return end
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if hrp and not self.jumpCooldown then
            self.jumpCooldown = true
            
            local jumpForce = self.customJumpPower * 1.8
            hrp.AssemblyLinearVelocity = Vector3.new(
                hrp.AssemblyLinearVelocity.X,
                jumpForce,
                hrp.AssemblyLinearVelocity.Z
            )
            
            task.wait(0.1)
            self.jumpCooldown = false
        end
    end,
    
    -- Método 4: CFrame teleport para cima (proteção muito forte)
    Method4 = function(self)
        local character = LocalPlayer.Character
        if not character then return end
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if hrp and not self.jumpCooldown then
            self.jumpCooldown = true
            
            local jumpHeight = self.customJumpPower / 10
            hrp.CFrame = hrp.CFrame + Vector3.new(0, jumpHeight, 0)
            
            -- Adiciona velocidade para simular pulo natural
            hrp.Velocity = Vector3.new(
                hrp.Velocity.X,
                self.customJumpPower,
                hrp.Velocity.Z
            )
            
            task.wait(0.15)
            self.jumpCooldown = false
        end
    end,
    
    -- Detecção de proteção
    DetectProtection = function(self)
        local character = LocalPlayer.Character
        if not character then return end
        local humanoid = character:FindFirstChild("Humanoid")
        if not humanoid then return end
        
        local originalJump = humanoid.JumpPower
        local testJump = 100
        
        humanoid.JumpPower = testJump
        task.wait(0.1)
        
        if humanoid.JumpPower == testJump then
            self.protectionLevel = 0
            print("[Infinite Jump] 🟢 Sem proteção - Método Direto")
        elseif humanoid.JumpPower ~= testJump and humanoid.JumpPower ~= originalJump then
            self.protectionLevel = 1
            print("[Infinite Jump] 🟡 Proteção média - Método Velocity")
        else
            self.protectionLevel = 2
            print("[Infinite Jump] 🔴 Proteção forte - Método Híbrido")
        end
        
        humanoid.JumpPower = originalJump
    end,
    
    -- Função de pulo
    OnJumpRequest = function(self)
        if not self.jumpEnabled then return end
        
        -- Atualiza valor customizado
        if getgenv().CAI_VALUE then
            self.customJumpPower = getgenv().CAI_VALUE
        end
        
        -- Aplica método baseado na proteção
        pcall(function()
            if self.protectionLevel == 0 then
                self:Method1()
                local character = LocalPlayer.Character
                if character then
                    local humanoid = character:FindFirstChild("Humanoid")
                    if humanoid then
                        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                    end
                end
            elseif self.protectionLevel == 1 then
                self:Method2()
            elseif self.protectionLevel == 2 then
                self:Method3()
            else
                self:Method4()
            end
        end)
    end,
    
    -- Inicializar
    StartInfiniteJump = function(self)
        self.jumpEnabled = true
        self:DetectProtection()
        
        -- Atualiza JumpPower constantemente
        self.connections.jumpLoop = RunService.Heartbeat:Connect(function()
            if not self.jumpEnabled then return end
            
            -- Atualiza valor se mudou
            if getgenv().CAI_VALUE and getgenv().CAI_VALUE ~= self.customJumpPower then
                self.customJumpPower = getgenv().CAI_VALUE
                print("[Infinite Jump] 🦘 Novo poder de pulo:", self.customJumpPower)
            end
            
            -- Mantém JumpPower
            if self.protectionLevel == 0 then
                self:Method1()
            end
        end)
        
        -- Detecta espaço pressionado para pular infinitamente
        self.connections.jumpInput = UserInputService.JumpRequest:Connect(function()
            self:OnJumpRequest()
        end)
        
        -- Monitora mudanças de personagem
        self.connections.charAdded = LocalPlayer.CharacterAdded:Connect(function(newChar)
            task.wait(0.5)
            self:DetectProtection()
        end)
        
        -- Monitora reset de JumpPower
        local character = LocalPlayer.Character
        if character then
            local humanoid = character:FindFirstChild("Humanoid")
            if humanoid then
                self.connections.jumpChanged = humanoid:GetPropertyChangedSignal("JumpPower"):Connect(function()
                    if self.jumpEnabled and humanoid.JumpPower ~= self.customJumpPower and self.protectionLevel == 0 then
                        self.protectionLevel = 1
                        print("[Infinite Jump] ⚠️ Anti-cheat detectado! Mudando método")
                    end
                end)
            end
        end
        
        print("[Infinite Jump] ✅ Ativado! Poder:", self.customJumpPower)
    end,
    
    -- Desativar
    DisableInfiniteJump = function(self)
        self.jumpEnabled = false
        
        for _, conn in pairs(self.connections) do
            if conn then
                conn:Disconnect()
            end
        end
        
        self.connections = {}
        
        -- Restaurar JumpPower
        local character = LocalPlayer.Character
        if character then
            local humanoid = character:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.JumpPower = self.defaultJumpPower
            end
        end
        
        print("[Infinite Jump] ❌ Desativado")
    end
}

Scripts["Infinite Jump"] = {
    On = function()
        InfiniteJumpEnabled = true
        InfiniteJumpModule:StartInfiniteJump()
        print("[Infinite Jump] ✅ Ativado com bypass avançado")
    end,
    
    Off = function()
        InfiniteJumpEnabled = false
        InfiniteJumpModule:DisableInfiniteJump()
        print("[Infinite Jump] ❌ Desativado")
    end
}

-- =============================================================
-- [ FUNÇÃO FLY CAR INTEGRADA - SEM AUTO-ATIVAÇÃO ]
-- =============================================================
local FlyCarModule = {
    isActive = false,
    heartbeatConnection = nil,
    renderSteppedConnection = nil,
    charAddedConnection = nil,
    player = Players.LocalPlayer,
    char = nil,
    hum = nil,
    root = nil,
    camera = workspace.CurrentCamera,
}

-- ================= INICIALIZAÇÃO =================
function FlyCarModule:Initialize()
    print("[Fly Car] 🔄 Iniciando XYZ Hybrid Fly Car...")
    self.char = self.player.Character or self.player.CharacterAdded:Wait()
    self.hum = self.char:WaitForChild("Humanoid")
    self.root = self.char:WaitForChild("HumanoidRootPart")
    self.camera = workspace.CurrentCamera

    -- Anti-detection bypass (sempre ativo, mesmo quando o fly não está ativo)
    pcall(function()
        local mt = getrawmetatable(game)
        local oldNamecall = mt.__namecall
        setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            
            -- Bypass Kick/Ban detection
            if method == "Kick" or method == "kick" then
                return wait(9e9)
            end
            
            -- Bypass FireServer detection (anti-cheat)
            if method == "FireServer" or method == "InvokeServer" then
                if tostring(self):lower():find("anticheat") or
                   tostring(self):lower():find("cheat") or
                   tostring(self):lower():find("exploit") or
                   tostring(self):lower():find("ban") or
                   tostring(self):lower():find("detection") then
                    return wait(9e9)
                end
            end
            
            return oldNamecall(self, ...)
        end)
        setreadonly(mt, true)
    end)

    -- Anti-AFK
    pcall(function()
        local VirtualUser = game:GetService("VirtualUser")
        self.player.Idled:Connect(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end)
end

-- ================= ANTI-FLING SYSTEM =================
function FlyCarModule:AntiFling()
    pcall(function()
        local char = self.player.Character
        if not char then return end
        
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                if part.AssemblyLinearVelocity.Magnitude > 250 then
                    part.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                end
                
                if part.AssemblyAngularVelocity.Magnitude > 100 then
                    part.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                end
            end
        end
        
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            if hrp.AssemblyLinearVelocity.Magnitude > 250 then
                hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
            end
        end
    end)
end

-- ================= ANTI-FLING PARA VEÍCULOS =================
function FlyCarModule:AntiFlingVehicle(vehicle)
    pcall(function()
        if not vehicle then return end
        
        for _, part in pairs(vehicle:GetDescendants()) do
            if part:IsA("BasePart") then
                if part.AssemblyLinearVelocity.Magnitude > 500 then
                    part.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                end
                
                if part.AssemblyAngularVelocity.Magnitude > 100 then
                    part.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                end
            end
        end
    end)
end

-- ================= BYPASS: HUMANOID STATE PROTECTION =================
function FlyCarModule:ProtectStates()
    pcall(function()
        local char = self.player.Character
        if char and char:FindFirstChild("Humanoid") then
            local hum = char.Humanoid
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
        end
    end)
end

-- ================= GOD MODE =================
function FlyCarModule:GodMode()
    pcall(function()
        local char = self.player.Character
        if char and char:FindFirstChild("Humanoid") then
            local hum = char.Humanoid
            hum.MaxHealth = math.huge
            hum.Health = math.huge
        end
    end)
end

-- ================= PEGAR VEÍCULO =================
function FlyCarModule:GetVehicle()
    local char = self.player.Character
    if not char then return nil end
    
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return nil end
    
    local seat = hum.SeatPart
    if seat and seat:IsA("VehicleSeat") then
        return seat.Parent
    end
    
    return nil
end

-- ================= MANTER COLISÃO =================
function FlyCarModule:KeepCollision(vehicle)
    pcall(function()
        if vehicle then
            for _, part in pairs(vehicle:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
    end)
end

-- ================= CLEANUP PHYSICS =================
function FlyCarModule:CleanupPhysics()
    pcall(function()
        -- Cleanup veículo
        local vehicle = self:GetVehicle()
        if vehicle then
            local primaryPart = vehicle.PrimaryPart or vehicle:FindFirstChild("VehicleSeat")
            if primaryPart then
                if primaryPart:FindFirstChild("StableBV") then primaryPart.StableBV:Destroy() end
                if primaryPart:FindFirstChild("StableBG") then primaryPart.StableBG:Destroy() end
            end
        end
        
        -- Cleanup personagem
        local char = self.player.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            local hrp = char.HumanoidRootPart
            if hrp:FindFirstChild("StableBV") then hrp.StableBV:Destroy() end
            if hrp:FindFirstChild("StableBG") then hrp.StableBG:Destroy() end
        end
    end)
end

-- ================= ATIVAR FLY CAR =================
function FlyCarModule:EnableFlyCar()
    if self.isActive then 
        print("[Fly Car] ⚠️ Já está ativo!")
        return 
    end
    
    print("[Fly Car] 🚀 Ativando XYZ Hybrid Fly Car...")
    
    -- Atualiza referências
    self.char = self.player.Character or self.player.CharacterAdded:Wait()
    self.hum = self.char:WaitForChild("Humanoid")
    self.root = self.char:WaitForChild("HumanoidRootPart")
    self.camera = workspace.CurrentCamera
    
    self.isActive = true
    self:GodMode()
    self:ProtectStates()
    
    -- Conectar loops
    self.renderSteppedConnection = RunService.RenderStepped:Connect(function()
        if not self.isActive then return end
        
        pcall(function()
            local char = self.player.Character
            if not char then return end
            
            local hum = char:FindFirstChildOfClass("Humanoid")
            if not hum then return end
            
            local vehicle = self:GetVehicle()
            -- ANTI-FLING SEMPRE ATIVO
            self:AntiFling()
            if vehicle then
                self:AntiFlingVehicle(vehicle)
            end
            
            if vehicle and hum.SeatPart then
                -- ================= MODO VEÍCULO =================
                self:KeepCollision(vehicle)
                self:ProtectStates()
                self:GodMode()
                
                local seat = hum.SeatPart
                local target = vehicle.PrimaryPart or seat
                
                if not target or not target:IsA("BasePart") then
                    target = seat
                end
                
                local cam = self.camera
                local speed = tonumber(getgenv().CAI_VALUE) or 100
                
                -- BODY MOVERS NO VEÍCULO
                local bv = target:FindFirstChild("StableBV") or Instance.new("BodyVelocity")
                if not bv.Parent then
                    bv.Name = "StableBV"
                    bv.Parent = target
                end
                bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                
                local bg = target:FindFirstChild("StableBG") or Instance.new("BodyGyro")
                if not bg.Parent then
                    bg.Name = "StableBG"
                    bg.Parent = target
                end
                bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                bg.P = 9e4
                bg.D = 500
                
                -- STABILIZER
                local look = cam.CFrame.LookVector
                bg.CFrame = CFrame.new(target.Position, target.Position + Vector3.new(look.X, 0, look.Z))
                
                -- CONTROLE ANALÓGICO
                if hum.MoveDirection.Magnitude > 0 then
                    bv.Velocity = cam.CFrame.LookVector * speed
                else
                    bv.Velocity = Vector3.new(0, 0, 0)
                end
                
                -- FÍSICA DO VEÍCULO
                for _, part in pairs(vehicle:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = true
                        part.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0.5)
                    end
                end
                
                -- PREVENIR EJEÇÃO
                hum.Sit = true
                
                -- NETWORK OWNERSHIP
                for _, part in pairs(vehicle:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part:SetNetworkOwner(self.player)
                    end
                end
                
            else
                -- ================= MODO A PÉ =================
                local root = char:FindFirstChild("HumanoidRootPart")
                if root and hum then
                    local cam = self.camera
                    local speed = tonumber(getgenv().CAI_VALUE) or 100
                    
                    local bv = root:FindFirstChild("StableBV") or Instance.new("BodyVelocity")
                    if not bv.Parent then
                        bv.Name = "StableBV"
                        bv.Parent = root
                    end
                    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                    
                    local bg = root:FindFirstChild("StableBG") or Instance.new("BodyGyro")
                    if not bg.Parent then
                        bg.Name = "StableBG"
                        bg.Parent = root
                    end
                    bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                    bg.P = 9e4
                    
                    local look = cam.CFrame.LookVector
                    bg.CFrame = CFrame.new(root.Position, root.Position + Vector3.new(look.X, 0, look.Z))
                    
                    if hum.MoveDirection.Magnitude > 0 then
                        bv.Velocity = cam.CFrame.LookVector * speed
                    else
                        bv.Velocity = Vector3.new(0, 0, 0)
                    end
                    
                    root.CanCollide = false
                    hum.PlatformStand = true
                end
            end
        end)
    end)
    
    -- ANTI-FLING HEARTBEAT
    self.heartbeatConnection = RunService.Heartbeat:Connect(function()
        if not self.isActive then return end
        
        pcall(function()
            local char = self.player.Character
            if not char then return end
            
            local hum = char:FindFirstChildOfClass("Humanoid")
            
            -- ANTI-FLING CONTÍNUO
            self:AntiFling()
            
            local vehicle = self:GetVehicle()
            if vehicle then
                self:AntiFlingVehicle(vehicle)
            end
            
            -- PREVENIR EJEÇÃO DO ASSENTO
            if hum and hum.SeatPart then
                hum.Sit = true
            end
        end)
    end)
    
    -- RECONECTAR AO MORRER
    self.charAddedConnection = self.player.CharacterAdded:Connect(function(newChar)
        print("[Fly Car] 💀 Personagem morreu, reconectando...")
        
        self.char = newChar
        self.hum = newChar:WaitForChild("Humanoid")
        self.root = newChar:WaitForChild("HumanoidRootPart")
        
        task.wait(0.5)
        
        if self.isActive then
            self:GodMode()
            self:ProtectStates()
        end
    end)
    
    print("[Fly Car] ✅ Ativado! Velocidade:", getgenv().CAI_VALUE or 100)
end

-- ================= DESATIVAR FLY CAR =================
function FlyCarModule:DisableFlyCar()
    if not self.isActive then 
        print("[Fly Car] ⚠️ Já está desativado!")
        return 
    end
    
    print("[Fly Car] 🛑 Desativando...")
    
    self.isActive = false
    
    -- Desconectar conexões
    if self.heartbeatConnection then
        self.heartbeatConnection:Disconnect()
        self.heartbeatConnection = nil
    end
    
    if self.renderSteppedConnection then
        self.renderSteppedConnection:Disconnect()
        self.renderSteppedConnection = nil
    end
    
    if self.charAddedConnection then
        self.charAddedConnection:Disconnect()
        self.charAddedConnection = nil
    end
    
    -- Limpar física
    self:CleanupPhysics()
    
    -- Restaurar estados
    pcall(function()
        if self.hum then
            self.hum.PlatformStand = false
            self.hum.Sit = false
        end
    end)
    
    print("[Fly Car] ✅ Desativado")
end

-- Inicializar o módulo (sem auto-ativar)
FlyCarModule:Initialize()

-- Adicionar ao toggle do CAI HUB
Scripts["Fly Car"] = {
    On = function()
        FlyCarModule:EnableFlyCar()
    end,
    
    Off = function()
        FlyCarModule:DisableFlyCar()
    end
}

-- =============================================================
-- [ CONFIGURAÇÕES DE TEMA ]
-- =============================================================
local ThemeColor = Color3.fromRGB(255, 140, 0)
local DarkOrange = Color3.fromRGB(130, 60, 0)

-- ================= GUI BASE =================

local gui = Instance.new("ScreenGui", CoreGui)
gui.Name = "CAI_HUB"
gui.ResetOnSpawn = false

-- ================= JANELA PRINCIPAL =================

-- ALTURA REDUZIDA: de 320 para 280 (menos esticada para cima)
local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0,225,0,280)  -- Altura reduzida aqui
main.Position = UDim2.new(0.5,0,0.5,0)
main.AnchorPoint = Vector2.new(0.5,0.5)
main.BackgroundColor3 = Color3.fromRGB(10,10,10)
main.BorderSizePixel = 0
main.Visible = false
Instance.new("UICorner", main).CornerRadius = UDim.new(0,12)

local border = Instance.new("UIStroke", main)
border.Thickness = 2.5
border.Color = ThemeColor
local borderGradient = Instance.new("UIGradient", border)
borderGradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, DarkOrange),
    ColorSequenceKeypoint.new(0.5, ThemeColor),
    ColorSequenceKeypoint.new(1, DarkOrange)
}

local header = Instance.new("Frame", main)
header.Size = UDim2.new(1,0,0,40)
header.BackgroundColor3 = Color3.fromRGB(15,15,15)
Instance.new("UICorner", header).CornerRadius = UDim.new(0,12)

local title = Instance.new("TextLabel", header)
title.Size = UDim2.new(1,0,1,0)
title.BackgroundTransparency = 1
title.Text = "CAI HUB"
title.Font = Enum.Font.GothamBlack
title.TextSize = 15
title.TextColor3 = ThemeColor

-- Lógica de Arrastar Main (Persistente)
local dragging, dragStart, startPos
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function() dragging = false end)

-- Ajustar conteúdo para nova altura
local content = Instance.new("ScrollingFrame", main)
content.Position = UDim2.new(0,10,0,50)
content.Size = UDim2.new(1,-20,1,-60)
content.CanvasSize = UDim2.new(0,0,0,0)
content.ScrollBarThickness = 2
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarImageColor3 = ThemeColor

local contentLayout = Instance.new("UIListLayout", content)
contentLayout.Padding = UDim.new(0,6)
contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    content.CanvasSize = UDim2.new(0,0,0,contentLayout.AbsoluteContentSize.Y+10)
end)

-- ================= BOLINHA MÓVEL (TRANSPARENTE) =================

local floatButton = Instance.new("TextButton", gui)
floatButton.Size = UDim2.new(0,60,0,60)
floatButton.Position = UDim2.new(0,20,0.5,-30)
floatButton.BackgroundTransparency = 1
floatButton.Text = "⚒️"
floatButton.Font = Enum.Font.GothamBlack
floatButton.TextSize = 40
floatButton.TextColor3 = Color3.fromRGB(255,255,255)
floatButton.ZIndex = 1000

local f_dragging, f_dragStart, f_startPos, movedFloat = false, nil, nil, false
floatButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        f_dragging = true
        f_dragStart = input.Position
        f_startPos = floatButton.Position
        movedFloat = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if f_dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - f_dragStart
        if delta.Magnitude > 5 then movedFloat = true end
        floatButton.Position = UDim2.new(f_startPos.X.Scale, f_startPos.X.Offset + delta.X, f_startPos.Y.Scale, f_startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function() f_dragging = false end)

-- ================= WIDGETS =================

local function CreateSlider(parent, placeholder)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(1,0,0,36)
    card.BackgroundColor3 = Color3.fromRGB(18,18,18)
    Instance.new("UICorner", card).CornerRadius = UDim.new(0,8)
    local sStroke = Instance.new("UIStroke", card)
    sStroke.Color = DarkOrange
    sStroke.Thickness = 1.5

    local box = Instance.new("TextBox", card)
    box.Size = UDim2.new(1,-20,1,0)
    box.Position = UDim2.new(0,10,0,0)
    box.BackgroundTransparency = 1
    box.PlaceholderText = placeholder
    box.Text = tostring(getgenv().CAI_VALUE or 50)
    box.TextColor3 = Color3.fromRGB(255,255,255)
    box.Font = Enum.Font.GothamBold
    box.TextSize = 12
    box.ClearTextOnFocus = false
    box.FocusLost:Connect(function()
        local num = tonumber(box.Text)
        if num then
            num = math.clamp(num, 16, 500)
            getgenv().CAI_VALUE = num
            box.Text = tostring(num)
            print("[Slider] Valor ajustado para: " .. num)
        else
            box.Text = tostring(getgenv().CAI_VALUE or 50)
        end
    end)
end

local function CreateToggle(parent, text)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(1,0,0,34)
    card.BackgroundColor3 = Color3.fromRGB(18,18,18)
    Instance.new("UICorner", card).CornerRadius = UDim.new(0,8)
    local tStroke = Instance.new("UIStroke", card)
    tStroke.Color = Color3.fromRGB(40,40,40)
    
    local label = Instance.new("TextLabel", card)
    label.Position = UDim2.new(0,10,0,0)
    label.Size = UDim2.new(1,-60,1,0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.Font = Enum.Font.GothamBold
    label.TextSize = 11
    label.TextColor3 = Color3.fromRGB(200,200,200)
    label.TextXAlignment = Enum.TextXAlignment.Left

    local switch = Instance.new("Frame", card)
    switch.Size = UDim2.new(0,30,0,14)
    switch.Position = UDim2.new(1,-40,0.5,0)
    switch.AnchorPoint = Vector2.new(0,0.5)
    switch.BackgroundColor3 = Color3.fromRGB(35,35,35)
    Instance.new("UICorner", switch).CornerRadius = UDim.new(1,0)

    local knob = Instance.new("Frame", switch)
    knob.Size = UDim2.new(0,10,0,10)
    knob.Position = UDim2.new(0,2,0.5,0)
    knob.AnchorPoint = Vector2.new(0,0.5)
    knob.BackgroundColor3 = Color3.fromRGB(255,255,255)
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1,0)

    local state = false
    local sP, sT
    card.InputBegan:Connect(function(i) 
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then 
            sP, sT = i.Position, tick() 
        end 
    end)
    
    card.InputEnded:Connect(function(i)
        if sP and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
            if (i.Position - sP).Magnitude < 10 and (tick() - sT) < 0.3 then
                state = not state
                TweenService:Create(switch, TweenInfo.new(0.2), {BackgroundColor3 = state and ThemeColor or Color3.fromRGB(35,35,35)}):Play()
                TweenService:Create(tStroke, TweenInfo.new(0.2), {Color = state and ThemeColor or Color3.fromRGB(40,40,40)}):Play()
                knob:TweenPosition(state and UDim2.new(1,-12,0.5,0) or UDim2.new(0,2,0.5,0), "Out", "Quad", 0.15, true)
                if Scripts[text] then 
                    if state then 
                        Scripts[text].On() 
                    else 
                        Scripts[text].Off() 
                    end 
                end
            end
            sP = nil
        end
    end)
end

-- ================= MONTAGEM =================

CreateSlider(content, "Valor Speed/Jump (16-500)")

local sorted = {}
for n in pairs(Scripts) do table.insert(sorted, n) end
table.sort(sorted)
for _, name in ipairs(sorted) do CreateToggle(content, name) end

-- ================= ABRIR/FECHAR PERSISTENTE =================

local isOpen = false
local originalSize = main.Size

floatButton.MouseButton1Click:Connect(function()
    if movedFloat then return end
    
    isOpen = not isOpen
    if isOpen then
        main.Visible = true
        main.Size = UDim2.new(0,0,0,0)
        TweenService:Create(main, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = originalSize}):Play()
    else
        local tw = TweenService:Create(main, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size = UDim2.new(0,0,0,0)})
        tw:Play()
        tw.Completed:Connect(function() if not isOpen then main.Visible = false end end)
    end
end)

-- ================= ANIMAÇÃO DO GRADIENTE =================

task.spawn(function()
    local r = 0
    while task.wait(0.04) do
        r = (r + 1) % 360
        borderGradient.Rotation = r
    end
end)

-- ================= LIMPEZA AUTOMÁTICA =================

Players.LocalPlayer.CharacterAdded:Connect(function()
    if AureaESP.Enabled then
        task.wait(2)
        AureaESP:DisableAurea()
        task.wait(0.5)
        AureaESP:EnableAurea()
    end
end)

print("=========================================")
print("[CAI HUB] ✅ Script completo carregado!")
print("[Áurea] ⚪ ESP BRANCO COM BORDAS PRETAS")
print("[Áurea] 📝 Nomes com fundo TRANSPARENTE")
print("[GOOD Mod] ✅ God Mode com imortalidade e proteções")
print("[Fly] ✅ Integrado - Use WASD + câmera para voar")
print("[Fly Car] ✅ Integrado - XYZ Hybrid Fly Car com Anti-Fling e God Mode")
print("[Touch FLING] ✅ Integrado - Toque para ativar")
print("[ANTE FLING] ✅ Proteção contra fling ativada")
print("[Invisível] ✅ Sem GUI - Use o toggle do CAI HUB")
print("[Raio-X] ✅ Funcional")
print("[Speed Boost] ✅ Use slider para velocidade")
print("[Infinite Jump] ✅ Bypass avançado")
print("=========================================")