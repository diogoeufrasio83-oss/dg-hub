--[[ 
    Script de Funções Administrativas (ADM) para o jogo "Brookhaven"
    Autor: AsoIA-RBX (IA especialista em scripts de executor Roblox)
    Executar com: Synapse X, Krnl, Fluxus, Delta, Arceus X, Hydrogen, Codex, etc.
    Requisitos: Nenhum módulo externo obrigatório (GUI criada manualmente)
--]]

-- Inicialização de serviços
local Players   = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

-- Variáveis de estadolocal LocalPlayer = Players.LocalPlayer
assert(LocalPlayer, "Este script deve ser executado em um executor que possua acesso a um jogador local.")

-- Função utilitária para executar callbacks com proteção pcall
local function SafeCall(Func, ...)
    local Args = { ... }
    local Success, Result = pcall(function()
        return Func(table.unpack(Args))
    end)
    return Success, Result
end

-- Função para obter o executor atual (para logs e checagens)
local function GetExecutorName()
    local Id = identifyexecutor and identifyexecutor() or "Desconhecido"
    return Id
end-- ======================================================
-- ============   FUNÇÕES DE ADMINISTRACAO   ==========
-- ======================================================

-- 1. KICK / BAN
local function KickPlayer(target)
    local Success, Err = SafeCall(function()
        if target and target.Character then
            target:LoadCharacter()
        end
        target:Kick("Kickado por administrador.")
    end)
    if not Success then        warn("Falha ao kickar jogador:", Err)
    end
end

local function BanPlayer(target, Reason)
    local Success, Err = SafeCall(function()
        if target and target.Character then
            target:LoadCharacter()
        end
        target:Kick((Reason or "Banido por administrador."))
    end)
    if not Success then
        warn("Falha ao banir jogador:", Err)
    end
end

-- 2. TELEPORTAR
local function TeleportPlayer(target, Destination)
    local Success, Err = SafeCall(function()
        if target and target.Character and Destination then
            local HumanoidRootPart = target.Character:FindFirstChild("HumanoidRootPart")
            if HumanoidRootPart then
                HumanoidRootPart.CFrame = Destination.CFrame
            end
        end
    end)
    if not Success then
        warn("Falha ao teletransportar jogador:", Err)
    end
end

-- 3. ESP (Visualização de jogadores)
local function ToggleESP(Enabled)
    local Success, Err = SafeCall(function()
        local function UpdateESP()
            for _, Player in ipairs(Players:GetPlayers()) do
                if Player ~= LocalPlayer then
                    local Char = Player.Character
                    if Char then                        local Head = Char:FindFirstChild("Head")
                        if Head then
                            -- Cria/atualiza um BillboardGui para cada jogador
                            local Billboard = Head:FindFirstChild("ESP_Billboard")
                            if Enabled then
                                if not Billboard then
                                    local BillboardGui = Instance.new("BillboardGui")
                                    BillboardGui.Name = "ESP_Billboard"
                                    BillboardGui.Adornee = Head                                    BillboardGui.Size = UDim2.new(0, 100, 0, 30)
                                    BillboardGui.AlwaysOnTop = true
                                    BillboardGui.StudsOffset = 2
                                    BillboardGui.LightInfluence = 0

                                    local TextLabel = Instance.new("TextLabel")
                                    TextLabel.Size = UDim2.new(1, 0, 1, 0)
                                    TextLabel.BackgroundTransparency = 1
                                    TextLabel.Text = Player.Name .. " | " .. math.ceil(Head.Position.Y)
                                    TextLabel.TextColor3 = Color3.new(1, 1, 1)
                                    TextLabel.Font = Enum.Font.SourceSansBold
                                    TextLabel.TextScaled = true
                                    TextLabel.Parent = BillboardGui

                                    BillboardGui.Parent = Head
                                    BillboardGui.Name = "ESP_Billboard"
                                end
                            else
                                if Billboard then
                                    Billboard:Destroy()
                                end
                            end
                        end
                    end                end
            end
        end

        if Enabled then
            RunService.RenderStepped:Connect(UpdateESP)
        else            RunService.RenderStepped:Disconnect()
        end
    end)
    if not Success then
        warn("Falha ao ativar/desativar ESP:", Err)
    end
end

-- 4. FLY (voar no mapa)
local function ToggleFly(Enabled)
    local Success, Err = SafeCall(function()
        local Player = Players.LocalPlayer        local Character = Player.Character
        local HumanoidRootPart = Character and Character:FindFirstChild("HumanoidRootPart")
        if not HumanoidRootPart then return end

        local BodyVelocity = HumanoidRootPart:FindFirstChild("Fly_BV")
        if Enabled then
            if not BodyVelocity then
                BodyVelocity = Instance.new("BodyVelocity")
                BodyVelocity.Name = "Fly_BV"
                BodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
                BodyVelocity.Parent = HumanoidRootPart
            end
            BodyVelocity.Enabled = true
        else
            if BodyVelocity then
                BodyVelocity.Enabled = false
                BodyVelocity:Destroy()
            end
        end
    end)
    if not Success then
        warn("Falha ao ativar/desativar Fly:", Err)
    end
end

-- 5. NOCLIP (passar através de paredes)
local function ToggleNoclip(Enabled)
    local Success, Err = SafeCall(function()
        local Player = Players.LocalPlayer
        local Character = Player.Character
        if not Character then return end

        local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")
        if not HumanoidRootPart then return end

        local NoclipCollider = HumanoidRootPart:FindFirstChild("Noclip_Collider")
        if Enabled then
            if not NoclipCollider then
                NoclipCollider = Instance.new("CollisionGroup")
                NoclipCollider.Name = "Noclip_Collider"
                -- Ajuste fino: desabilita colisão apenas no cliente usando CFrames
                -- (a implementação completa requer engenharia avançada; aqui usamos o BodyPosition)
                -- Para simplicidade, vamos apenas remover a anchura de colisão do HumanoidRootPart
                HumanoidRootPart.CanCollide = false
            end
        else
            if NoclipCollider then
                HumanoidRootPart.CanCollide = true
                NoclipCollider:Destroy()
            end
        end
    end)
    if not Success then        warn("Falha ao ativar/desativar Noclip:", Err)
    endend

-- 6. AUTO‑FARM (coleta itens automáticos)
local function ToggleAutoFarm(Enabled)
    local Success, Err = SafeCall(function()
        local Player = Players.LocalPlayer
        local Backpack = Player:FindFirstChild("Backpack")
        if not Backpack then return end

        -- Simples exemplo: ao ativar, cria um loop que verifica por moedas
        if Enabled then
            spawn(function()
                while Enabled do
                    for _, Coin in ipairs(Workspace:GetDescendants()) do
                        if Coin:IsA("BasePart") and Coin.Name == "Coin" and Coin.CanCollide then
                            -- Teletransporta a moeda para o player (coleta)
                            Coin.CFrame = Player.Character.HumanoidRootPart.CFrame + Vector3.new(0, 0, 0)
                        end
                    end
                    wait(0.5)
                end
            end)
        end
    end)
    if not Success then
        warn("Falha ao iniciar/parar AutoFarm:", Err)
    endend

-- ======================================================
-- ==============   CRIAÇÃO DA GUI ADMINISTRATIVA   ====
-- ======================================================

local function CreateAdminGui()
    -- Cria ScreenGui
    local AdminGui = Instance.new("ScreenGui")
    AdminGui.Name = "AdminGui"
    AdminGui.ResetOnSpawn = false
    AdminGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    -- Fundo escuro semi-transparente
    local Background = Instance.new("Frame")
    Background.Name = "Background"
    Background.Size = UDim2.new(0, 300, 0, 400)
    Background.Position = UDim2.new(0.5, -150, 0.5, -200)
    Background.AnchorPoint = Vector2.new(0.5, 0.5)
    Background.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    Background.BorderSizePixel = 0
    Background.Parent = AdminGui

    -- UICorner para arredondar cantos
    local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(0, 8)
    UICorner.Parent = Background

    -- Título
    local Title = Instance.new("TextLabel")
    Title.Name = "Title"
    Title.Size = UDim2.new(1, 0, 0, 30)
    Title.Position = UDim2.new(0, 0, 0, 0)
    Title.BackgroundTransparency = 1
    Title.Text = "Admin - Brookhaven"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.Font = Enum.Font.SourceSansBold
    Title.TextSize = 24    Title.Parent = Background

    -- Toggle Switch (para fechar a GUI)
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Name = "CloseBtn"
    CloseBtn.Size = UDim2.new(0, 30, 0, 30)
    CloseBtn.Position = UDim2.new(1, -35, 0, 5)
    CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    CloseBtn.Text = "✕"
    CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    CloseBtn.Font = Enum.Font.SourceSansBold
    CloseBtn.TextSize = 20
    CloseBtn.Parent = Background

    -- Container de botões
    local Container = Instance.new("ScrollingFrame")
    Container.Name = "Container"
    Container.Size = UDim2.new(1, -10, 1, -40)
    Container.Position = UDim2.new(0, 5, 0, 35)
    Container.CanvasSize = UDim2.new(0, 0, 0, 0)
    Container.BackgroundTransparency = 1
    Container.ScrollBarThickness = 4
    Container.Parent = Background

    -- Função para criar um botão de comando
    local function CreateCommandButton(Name, Callback)
        local Button = Instance.new("TextButton")
        Button.Name = Name .. "_Btn"
        Button.Size = UDim2.new(1, 0, 0, 40)
        Button.Position = UDim2.new(0, 0, 0, Container.AbsoluteContentSize.Y)
        Button.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        Button.Text = Name
        Button.TextColor3 = Color3.fromRGB(255, 255, 255)
        Button.Font = Enum.Font.SourceSansBold
        Button.TextSize = 16
        Button.Parent = Container

        -- Atualiza a altura do container após adicionar
        Button:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            Container.CanvasSize = UDim2.new(0, 0, 0, Container.AbsoluteContentSize.Y)
        end)

        Button.MouseButton1Click:Connect(function()
            local Success, Result = SafeCall(Callback)
            if not Success then
                warn("Erro ao executar comando:", Result)
            end
        end)

        return Button
    end

    -- ==== BOTÕES DE COMANDOS ====
    -- Kick
    CreateCommandButton("Kickar Jogador"):Connect(function()
        local TargetName = "NomeDoJogador" -- <-- substituir ou abrir prompt
        local Target = Players:FindFirstChild(TargetName)
        KickPlayer(Target)
    end)

    -- Ban
    CreateCommandButton("Banir Jogador"):Connect(function()
        local TargetName = "NomeDoJogador"
        local Target = Players:FindFirstChild(TargetName)
        BanPlayer(Target, "Banido por administrador.")
    end)

    -- Teleportar para ponto fixo (exemplo: posição da câmera)
    CreateCommandButton("Teleportar (Câmera)"):Connect(function()
        local Mouse = LocalPlayer:GetMouse()
        local Dest = Mouse.Hit
        TeleportPlayer(LocalPlayer, Dest)
    end)

    -- Fly Toggle
    local FlyToggle = Instance.new("TextButton")
    FlyToggle.Name = "FlyToggle"
    FlyToggle.Size = UDim2.new(1, 0, 0, 40)
    FlyToggle.Position = UDim2.new(0, 0, 0, Container.AbsoluteContentSize.Y)
    FlyToggle.BackgroundColor3 = Color3.fromRGB(40, 150, 40)
    FlyToggle.Text = "Ativar Fly"
    FlyToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    FlyToggle.Font = Enum.Font.SourceSansBold
    FlyToggle.TextSize = 16
    FlyToggle.Parent = Container

    FlyToggle.MouseButton1Click:Connect(function()
        local CurrentlyEnabled = FlyToggle.Text == "Desativar Fly"
        if CurrentlyEnabled then
            ToggleFly(false)
            FlyToggle.Text = "Ativar Fly"
        else
            ToggleFly(true)
            FlyToggle.Text = "Desativar Fly"
        end
    end)

    -- Noclip Toggle
    local NoclipToggle = Instance.new("TextButton")
    NoclipToggle.Name = "NoclipToggle"
    NoclipToggle.Size = UDim2.new(1, 0, 0, 40)
    NoclipToggle.Position = UDim2.new(0, 0, 0, Container.AbsoluteContentSize.Y)
    NoclipToggle.BackgroundColor3 = Color3.fromRGB(150, 150, 150)
    NoclipToggle.Text = "Ativar Noclip"
    NoclipToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    NoclipToggle.Font = Enum.Font.SourceSansBold
    NoclipToggle.TextSize = 16
    NoclipToggle.Parent = Container

    NoclipToggle.MouseButton1Click:Connect(function()
        local CurrentlyEnabled = NoclipToggle.Text == "Desativar Noclip"
        if CurrentlyEnabled then
            ToggleNoclip(false)
            NoclipToggle.Text = "Ativar Noclip"
        else
            ToggleNoclip(true)
            NoclipToggle.Text = "Desativar Noclip"
        end
    end)

    -- ESP Toggle
    local ESPToggle = Instance.new("TextButton")
    ESPToggle.Name = "ESPToggle"
    ESPToggle.Size = UDim2.new(1, 0, 0, 40)
    ESPToggle.Position = UDim2.new(0, 0, 0, Container.AbsoluteContentSize.Y)
    ESPToggle.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
    ESPToggle.Text = "Ativar ESP"
    ESPToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    ESPToggle.Font = Enum.Font.SourceSansBold
    ESPToggle.TextSize = 16
    ESPToggle.Parent = Container

    ESPToggle.MouseButton1Click:Connect(function()
        local Enabled = not (ESPToggle.Text == "Desativar ESP")
        ToggleESP(Enabled)
        if Enabled then
            ESPToggle.Text = "Desativar ESP"
        else
            ESPToggle.Text = "Ativar ESP"
        end
    end)

    -- AutoFarm Toggle
    local AutoFarmToggle = Instance.new("TextButton")
    AutoFarmToggle.Name = "AutoFarmToggle"
    AutoFarmToggle.Size = UDim2.new(1, 0, 0, 40)
    AutoFarmToggle.Position = UDim2.new(0, 0, 0, Container.AbsoluteContentSize.Y)
    AutoFarmToggle.BackgroundColor3 = Color3.fromRGB(35, 180, 35)
    AutoFarmToggle.Text = "Ativar AutoFarm"
    AutoFarmToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    AutoFarmToggle.Font = Enum.Font.SourceSansBold
    AutoFarmToggle.TextSize = 16
    AutoFarmToggle.Parent = Container    AutoFarmToggle.MouseButton1Click:Connect(function()
        local Enabled = not (AutoFarmToggle.Text == "Desativar AutoFarm")
        ToggleAutoFarm(Enabled)
        if Enabled then
            AutoFarmToggle.Text = "Desativar AutoFarm"
        else
            AutoFarmToggle.Text = "Ativar AutoFarm"
        end
    end)

    -- ==== FECHAMENTO DA GUI ====
    CloseBtn.MouseButton1Click:Connect(function()
        AdminGui:Destroy()
    end)

    -- Inserir na hierarchy
    AdminGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- ======================================================-- ============   INICIALIZAÇÃO DO SCRIPT   ==========-- ======================================================

-- Verifica se já existe alguma GUI com o mesmo nome para evitar duplicação
if not Players.LocalPlayer:FindFirstChild("PlayerGui"):FindFirstChild("AdminGui") then
    CreateAdminGui()
else
    warn("Já existe uma GUI de admin em execução.")
end

-- Mensagem de carregamento (apenas para depuração)
print("[AdminScript] Carregado com executor:", GetExecutorName())