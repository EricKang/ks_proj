local NewTurn = {
    OnDone = nil,
    tw_color = nil
}

NewTurn.__index = NewTurn

function NewTurn:New( transform, BattleScene )
    
    local self = {}

    setmetatable( self, NewTurn )

    self.transform   = transform
    self.BattleScene = BattleScene

    self.anim = transform:GetComponent( 'Animator' )
    self.bg   = transform:Find( 'bg' ):GetComponent( 'Image' )
    self.bg2  = transform:Find( 'bg2' ):GetComponent( 'Image' )
    self.bg3  = transform:Find( 'bg3' ):GetComponent( 'Image' )
    self.bg4  = transform:Find( 'bg4' ):GetComponent( 'Image' )
    self.turn = transform:Find( 'turn' ):GetComponent( 'Image' )
    self.small = transform:Find( 'small' ):GetComponent( 'Image' )
    self.line  = transform:Find( 'line' ):GetComponent( 'Image' )
    self.line_2 = transform:Find( 'line_2' ):GetComponent( 'Image' )
    self.line3 = transform:Find( 'line3' ):GetComponent( 'Image' )
    self.line3_2 = transform:Find( 'line3_2' ):GetComponent( 'Image' )

    self.c1 = transform:Find("colorC1/i"):GetComponent("Image")
    self.c2 = transform:Find("colorC1/i"):GetComponent("Image")
    self.c3 = transform:Find("colorC3/white"):GetComponent( 'Image' )

    transform.gameObject:SetActive( false )

    self.gameObject = transform.gameObject

    return self
end

function NewTurn:Show( on_done, isMe )
    
    self.transform.gameObject:SetActive( true )

    self.anim:SetInteger( 'state', 1 );
    Util.FixAnimationFrame(self.anim)
    self.OnDone = on_done

    if isMe then
        SeManager.Instance:PlaySe("my_turn");
        
        self.bg.sprite = self.BattleScene.Atlas["TurnBg1_1"];
        self.bg2.sprite = self.BattleScene.Atlas["TurnBg2_1"];
        self.bg3.sprite = self.BattleScene.Atlas["TurnBg4_1"];
        self.bg4.sprite = self.BattleScene.Atlas["TurnBg5_1"];
        self.turn.sprite = self.BattleScene.Atlas["TurnBg3_1"];
        self.small.sprite = self.BattleScene.Atlas["TurnBg6_1"];

        self.line.sprite = self.BattleScene.Atlas["TurnBg7_1"];
        self.line_2.sprite = self.BattleScene.Atlas["TurnBg7_1"];

        self.line3.sprite = self.BattleScene.Atlas["TurnBg8_1"];
        self.line3_2.sprite = self.BattleScene.Atlas["TurnBg8_1"];

        self.c1.color = Color32(0, 150, 255, 255)
        self.c2.color = Color32(0, 150, 255, 255)
        self.c3.color = Color32(0, 54, 255, 128)
    else
        SeManager.Instance:PlaySe("enemy_turn");

        self.bg.sprite = self.BattleScene.Atlas["TurnBg1_2"];
        self.bg2.sprite = self.BattleScene.Atlas["TurnBg2_2"];
        self.bg3.sprite = self.BattleScene.Atlas["TurnBg4_2"];
        self.bg4.sprite = self.BattleScene.Atlas["TurnBg5_2"];
        self.turn.sprite = self.BattleScene.Atlas["TurnBg3_2"];
        self.small.sprite = self.BattleScene.Atlas["TurnBg6_2"];


        self.line.sprite = self.BattleScene.Atlas["TurnBg7_2"];
        self.line_2.sprite = self.BattleScene.Atlas["TurnBg7_2"];

        self.line3.sprite = self.BattleScene.Atlas["TurnBg8_2"];
        self.line3_2.sprite = self.BattleScene.Atlas["TurnBg8_2"];

        self.c1.color = Color32(237, 46, 78, 255)
        self.c2.color = Color32(237, 46, 78, 255)
        self.c3.color = Color32(201, 1, 1, 255)
    end

    if self.tw_color ~= nil then
        
        self.tw_color:Kill();
    end

    self.tw_color = self.c3:DOColor( Color(0, 0, 0, 0.5), 0.3 ):SetDelay( 0.067 );
end

function NewTurn:Hide()
        
    self.transform.gameObject:SetActive( false )
end

function NewTurn:Finish()
        
    self.transform.gameObject:SetActive( false )

    if self.OnDone ~= nil then
        
        self.OnDone = nil
    end
    
end

return NewTurn