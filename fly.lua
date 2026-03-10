local Players = game:GetService("Players")local RunService = game:GetService("RunService")local UserInputService = game:GetService("UserInputService")local player = Players.LocalPlayerlocal character = player.Character or player.CharacterAdded:Wait()local rootPart = character:WaitForChild("HumanoidRootPart")local humanoid = character:WaitForChild("Humanoid")local camera = workspace.CurrentCameralocal flying = falselocal speed = 50 -- 비행 속도-- 물리 제어 객체 생성local linearVelocity = Instance.new("LinearVelocity")
linearVelocity.MaxForce = math.huge
linearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector6
linearVelocity.Attachment0 = rootPart:WaitForChild("RootAttachment")local alignOrientation = Instance.new("AlignOrientation")
alignOrientation.MaxTorque = math.huge
alignOrientation.Responsiveness = 20
alignOrientation.Mode = Enum.OrientationControlMode.OneAttachment
alignOrientation.Attachment0 = rootPart:WaitForChild("RootAttachment")-- 초기 상태는 비활성화
linearVelocity.Enabled = false
alignOrientation.Enabled = false
linearVelocity.Parent = rootPart
alignOrientation.Parent = rootPart-- 비행 상태 전환 함수local function toggleFly()
	flying = not flying
	if flying then
		humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
		humanoid:ChangeState(Enum.HumanoidStateType.Physics)
		linearVelocity.Enabled = true
		alignOrientation.Enabled = true
	else
		humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
		humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		linearVelocity.Enabled = false
		alignOrientation.Enabled = false
	endend-- 키 입력 처리 (E키를 누르면 비행 시작/종료)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.E then
		toggleFly()
	endend)-- 매 프레임마다 움직임 계산
RunService.RenderStepped:Connect(function()
	if not flying then return end
	
	local moveDirection = humanoid.MoveDirection
	local cameraCFrame = camera.CFrame
	
	-- 방향 계산
	local velocity = Vector3.new(0, 0, 0)
	
	if moveDirection.Magnitude > 0 then
		velocity = cameraCFrame:VectorToWorldSpace(Vector3.new(
			moveDirection.X, 
			0, 
			moveDirection.Z
		)) * speed
	end
	
	-- 상승/하강 (Space: 상승, LeftShift: 하강)
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
		velocity = velocity + Vector3.new(0, speed, 0)
	elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
		velocity = velocity - Vector3.new(0, speed, 0)
	end

	linearVelocity.VectorVelocity = velocity
	alignOrientation.CFrame = cameraCFrameend)
