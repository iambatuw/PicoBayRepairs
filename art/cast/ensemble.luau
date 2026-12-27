local function ensemble()
	local function scene(name) print("SCENE",name) end
	local names={"Hana","Kai","Jun","Nori","Ren","Aya","Ken","Emi","Yui","Sora"}
	local poses={
		-- Hip sway, lean, head tilt, gaze, hand positions and raised foot
		{ -.037,-.038,.128, .084, V(-.773,2.355,1.033), V(1.475,3.397,.543), 0,0},
		{ .016,.054,-.043, .028, V(-.996,1.733,.22), V(1.089,3.476,.485), 0,0},
		{ .035,-.05,.034, -.024, V(-.403,2.152,.765), V(.481,2.101,.713), 0,0},
		{ .042,.063,-.171,-.097, V(-.166,2.729,.815), V(.166,2.697,.816), 1,.423},
		{ -.048,.042,.028, .080, V(-.778,1.69,.664), V(.674,2.452,.669), 0,0},
		{ -.047,-.104,.135,.157, V(-.875,1.755,.41), V(1.35,3.41,.569), -1,.276},
		{ .014,.026,-.057,.179, V(-.699,1.756,.408), V(.725,1.756,.44), 0,0},
		{ .048,.123,-.166,-.146, V(-1.245,3.547,.355), V(1.409,2.237,.418), 1,.271},
		{ -.036,.084,.077,.135, V(-.493,2.113,.914), V(1.447,2.451,.84), 0,0},
		{ .017,-.055,.105,-.029, V(-1.158,3.013,.889), V(.69,1.763,.504), 0,0},
	}
	for i,name in names do
		local rig=Art.person(i)
		local pose=poses[i]
		local root=CF()
		local sway,lean,roll,gaze=pose[1],pose[2],pose[3],pose[4]
		local pelvis=CF(sway,if i<=8 then 1.88 else 1.535,0)
		local torso=pelvis*CF(0,.732,0)*rotate(.062,-.031,lean)
		rig.body:PivotTo(torso)
		local head=torso*CF(0,if i<=8 then 1.535 else 1.614,.024)*rotate(-.073,gaze,roll)
		rig.head:PivotTo(head)
		for s=-1,1,2 do
			local hip=pelvis*V(.327*s,0,0)
			if s==pose[7] then
				local limb=rig.limbs[s]
				local ankle=V(.378*s,floorHeight+pose[8],-.561)
				local knee=bend(hip,ankle,V(s*.338,0,1),.725)
				limb.thigh:PivotTo(orient(root,hip,knee))
				limb.calf:PivotTo(orient(root,knee,ankle))
				limb.foot:PivotTo(CF(ankle)*rotate(.592,.206*s,0))
			else
				leg(rig,root,s,hip,0,0,2.7)
			end
			local shoulder=torso*V(s*.65,.374,0)
			local target=pose[if s==-1 then 5 else 6]+V(0,if i<=8 then .345 else 0,0)
			arm(rig,root,s,shoulder,target,if target.Y>3 then 1 else 0)
		end
		if i==1 then
			local phone=Art.phone("FF7453",true)
			phone.Parent=rig.model
			phone:PivotTo(CF(pose[5])*CF(.174,.272,.17)*rotate(-.188,-.036,.117))
			Art.grip(rig):PivotTo(CF(pose[5])*CF(-.074,-.03,.206))
		elseif i==9 or i==10 then
			Art.equipment(rig,i==9)
			rig.item.Parent=nil
			rig.tool:PivotTo(CF(pose[5])*(if i==9 then rotate(.868,.263,.021) else rotate(0,.223,.151)))
		end
		scene(name)
		export(rig.model, CF())
	end
	for _,id in {"cat","otter","bird"} do
		local rig=Art.pet(id)
		local t=if id=="cat" then 1.631 elseif id=="otter" then 0.039 else .074
		animatePet(rig,CF(),t,false,id=="bird")
		scene(rig.model.Name)
		export(rig.model, CF())
	end
end
ensemble()
