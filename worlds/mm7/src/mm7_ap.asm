; MM7 Archipelago Patch
; Mega Man 7 (USA)

hirom

; Expand the original 2 MiB HiROM to 4 MiB.
freespacebyte $FF

org $FFFFFF
    db $FF

; Update the ROM-size header to 4 MiB.
org $C0FFD7
    db $0C

; SRAM configuration
!AP_SRAM_BOSS_FLAGS          = $306005
!AP_SRAM_WILY_FLAGS          = $306006
!AP_SRAM_WILY_ACCESS         = $306007
!AP_SRAM_ROBOT_MASTER_ACCESS = $306008
!AP_SRAM_UNIQUE_ITEMS        = $306009
!AP_SRAM_WEAPON_FLAGS        = $30600A
!AP_SRAM_RECV_INDEX          = $30600C
!AP_SRAM_BEAT                = $30600E
!AP_SRAM_LIVES               = $30600F
!AP_SRAM_ETANKS              = $306010
!AP_SRAM_WTANKS              = $306011
!AP_SRAM_STANKS              = $306012
!AP_SRAM_BOLTS               = $306013
!AP_SRAM_PICKUP_CHECKS       = $306015 ; 9 bytes, through $30601D

; Additional persistent Archipelago event flags.
!AP_SRAM_RUSH_FLAGS            = $30601E
!AP_SRAM_ITEM_FLAGS            = $30601F
!AP_SRAM_MEGA_FLAGS            = $306020
!AP_SRAM_MISC_FLAGS            = $306021
!AP_SRAM_PROTO_CHECKS          = $306022
!AP_SRAM_PROTO_ITEMS           = $306023
!AP_SRAM_BOSS_RUSH_FLAGS       = $306024
!AP_SRAM_GOAL_FLAGS            = $306025

org $C0FFD6
    db $02

org $C0FFD8
    db $03

; ============================================
; Disable vanilla SRAM write probe
; ============================================

org $C39084
    BRA $C39093
    NOP
    NOP

assert pc() == $C39088

; ============================================
; AP WRAM layout
; Using $7E1FA1-$7E1FDF.
; $7E1FA0 appears to be cleared during state transitions.
; ============================================

!AP_BOSS_FLAGS              = $7E1FA1
!AP_BOSS_FLAGS_2            = $7E1FA2
!AP_DEBUG_FLAGS             = $7E1FA3
!AP_ITEM_ID_LO              = $7E1FA4
!AP_ITEM_ID_HI              = $7E1FA5
!AP_EXECUTE_FLAG            = $7E1FA6
!AP_RECV_INDEX_LO           = $7E1FA7
!AP_RECV_INDEX_HI           = $7E1FA8
!AP_CONNECTION              = $7E1FA9
!AP_RUNTIME_START           = $7E1FA1
!MM7_PROTO_FLAGS            = $7E0B78

!AP_PROTO_CHECKS            = $7E1FA2 ; already AP_BOSS_FLAGS_2
!AP_PROTO_ITEMS             = $7E1FAA ; AP-owned randomized Proto clues
!AP_TEMP                    = $7E1FAB
!AP_GOAL_FLAGS              = $7E1FAC
!AP_PICKUP_FLAGS            = $7E1FB0 ; legacy alias for Rush flags
!AP_RUSH_FLAGS              = $7E1FB0
!AP_ITEM_FLAGS              = $7E1FB1
!AP_MEGA_FLAGS              = $7E1FB2 ; AP checked flags for $0BB1 mega items
!AP_MISC_FLAGS              = $7E1FB3
!AP_WILY_FLAGS              = $7E1FB4
!AP_WILY_ACCESS             = $7E1FB5
!AP_SELECTED_WILY_STAGE     = $7E1FB6
!AP_DRAW_WILY_NUMBER        = $7E1FB7
!AP_EXIT_UNIT_USED          = $7E1FB8
!AP_EXIT_UNIT_PAID_PENDING  = $7E1FB9
!AP_ROBOT_MASTER_ACCESS     = $7E1FBA
!AP_STAGE_SELECT_DIRTY      = $7E1FBB
!AP_SELECTED_CHECKPOINT     = $7E1FBC
!AP_LAST_STAGE_SELECT_ID    = $7E1FBD
!AP_DRAW_CHECKPOINT_NUMBER  = $7E1FBE
; Set to 1 when the current tracked pickup was a new AP check.
!AP_PICKUP_NEW_CHECK = $7E1FC0

; 9 bytes = 72 Pickupsanity locations maximum.
!AP_PICKUP_CHECKS = $7E1FC1 ; $7E1FC1-$7E1FC9

; Persistent Split-mode boss-rush completion bitmap.
; One bit per Robot Master rematch.
!AP_BOSS_RUSH_FLAGS = $7E1FCA

; Weapon and Rush equipment ownership (11 bits).
!AP_WEAPON_FLAGS = $7E1FCB

!AP_SAVE_READY = $7E1FCD ; 16-bit initialization marker

org $C07A9D
    JSL AP_BossRushCompleteHook
    RTS
    NOP
    NOP
    NOP
    NOP

assert pc() == $C07AA6

org $C07A76
    JSR AP_BossRushMarkHook
assert pc() == $C07A79

org $C076E9
    JSR AP_BossRushRestoreHook
assert pc() == $C076EC

org $C25664
    JSL AP_OneUpPickupGrantHook
    NOP
assert pc() == $C25669

org $C256BA
    JML AP_ETankPickupGrantHook
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
assert pc() == $C256C6

org $C256C6
    JML AP_WTankPickupGrantHook
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
assert pc() == $C256D2

org $C256D2
    JML AP_STankPickupGrantHook
    NOP
    NOP
    NOP
    NOP
assert pc() == $C256DA

; ============================================
; Pickupsanity capsule/bolt cleanup hooks
;
; These five call sites are specific to:
;   - Health capsules
;   - Weapon Energy capsules
;   - Bolts
;
; Vanilla at each address:
;   JSL $C108EF
; ============================================

org $C254C0
    JSL AP_PickupCleanupHook
assert pc() == $C254C4

org $C2550C
    JSL AP_PickupCleanupHook
assert pc() == $C25510

org $C255C0
    JSL AP_PickupCleanupHook
assert pc() == $C255C4

org $C255F6
    JSL AP_PickupCleanupHook
assert pc() == $C255FA

org $C25640
    JSL AP_PickupCleanupHook
assert pc() == $C25644

org $C256F1
    JSL AP_TrackedPickupMarkHook
assert pc() == $C256F5

; ============================================
; Selected checkpoint application
;
; Original:
;   C00C8B  STZ $0B74
;
; $0B74:
;   0 = stage entrance
;   1 = midpoint
;   2 = pre-boss
; ============================================

org $C00C8B
    JSR AP_ApplySelectedCheckpoint

org $C03388
    JSR AP_StageSelectInitHook

org $C034D0
    JSL AP_StageSelectNormalFrameHook
    NOP
    NOP

org $C0356D
    NOP
    NOP

; Wily stage-select graphics package hook.
; Original at C03376:
;   LDY #$0C
;   JSR $16D4
; The following JSR $0114 at C0337B is preserved.
org $C03376
    LDY #$0C

org $C034FA
    JSL AP_StageSelectWilyCycleHook
    NOP
    NOP
    NOP
    NOP

org $C03DF6
    JSL AP_PostOAMDrawHook
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

; ============================================
; New-game setup
; ============================================

org $C00C22
    JSL AP_ClearRuntime
    JSL AP_InitIntroStageFlag

    LDA #$01
    STA $0B7A
    STA $0B7B

    STZ $0B7C

    LDA #$82
    STA $0B77

    ; Set resources after all initialization.
    JSL AP_SetStartingResources

    ; Restore defeated bosses from SRAM.
    JSL AP_LoadBossFlags

    fillbyte $EA
    fill $06

assert pc() == $C00C48
; Vanilla RTS remains at $C00C48.

; ============================================
; Remove Rush Coil as a starting item
; ============================================

org $C00BFC
    LDA #$00 ; Rush Coil Ammo

org $C00C18
    LDA #$00 ; Rush Coil Ammo

; org $C00C54
;     JSR AP_SkipIntroStage
;     BRA $C00C81

; ============================================
; Main loop AP hook
; Replaces:
;   C000AF: JSR $315A
;   C000B2: INC $00D1
; ============================================

org $C000AF
    JSL AP_MainLoopHook
    NOP
    NOP

; ============================================
; Vanilla boss weapon grant left restored but bypassed.
; Boss rewards are AP-only via AP_StageExitAPOnlyBossGate.
; ============================================

org $C00DCB
    LDA #$80
    STA $0B83,X

; ============================================
; Stage select medal hook
; Original:
;   C038CC BD 83 0B    LDA $0B83,X
;   C038CF 10 05       BPL $C038D6
;   C038D1 DA          PHX
;   C038D2 20 02 39    JSR $3902
;   C038D5 FA          PLX
; ============================================

org $C038CC
    JSL AP_StageSelectPortraitHook
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

; ============================================
; Boss spawn defeated-state hook
; ============================================

org $C3035F
    JSL AP_LoadBossDefeatedState

; ============================================
; Proto Man meetings hook
; ============================================

org $C2C4B3
    JML AP_ProtoCloudMeetingGate
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

org $C2C4C8
    JML AP_ProtoTurboMeetingGate
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

org $C2C4D9
    JML AP_ProtoShieldEncounterGate
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

org $C3722E
    JML AP_ProtoShieldRewardCheck
    NOP

; ============================================
; AP-only boss reward gate.
; Always records the AP boss flag and skips vanilla weapon-get.
; ============================================

org $C00DBC
    JML AP_StageExitAPOnlyBossGate
    NOP

org $C047D9
    ; Check ownership / paid Exit Unit availability.
    JSL AP_CheckExitUnitAccess

    ; Not available or insufficient bolts -> vanilla failure.
    db $90, $28 ; BCC $C04807

    ; AP handles stage eligibility itself, including Wily stages.
    JML AP_ExitUnitMedalCheck

    ; Replace the remaining vanilla stage/medal checks through $C047EF.
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

assert pc() == $C047F0

; ============================================
; Paid Exit Unit inventory display
;
; Original:
;   C04E45  LDA $0BA4
;   C04E48  BIT #$20
;   C04E4A  BEQ $C04E51
;
; Real Exit Unit:
;   draw vanilla Exit Unit, no price.
;
; Paid Exit Unit only:
;   draw vanilla Exit Unit and configured
;   three-digit bolt price underneath.
;
; Neither:
;   leave the Exit Unit slot hidden.
; ============================================

org $C04E45
    JML AP_ExitUnitDisplayGate
    NOP
    NOP
    NOP

assert pc() == $C04E4C

; Wily unlock gate.
; Replaces vanilla all-weapons check with AP Wily Access Code checks.

org $C00DE1
    JML AP_WilyUnlockGate
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

; ============================================
; Wily Capsule defeated goal hook
; Original:
;   D8DAB4 EE CA 0B    INC $0BCA
;   D8DAB7 A9 08       LDA #$08
; ============================================

org $D8DAB4
    JSL AP_WilyCapsuleDefeatedHook
    NOP

; ============================================
; Rush Search spawn/check AP location hook
; Original:
;   D8D11F AD 97 0B    LDA $0B97
;   D8D122 10 03       BPL $D8D127
;   D8D124 4C DF D1    JMP $D1DF
;   D8D127 60          RTS
; ============================================

org $D8D11F
    JML AP_RushSearchSpawnCheck
    NOP
    NOP
    NOP
    NOP
    NOP

; ============================================
; Rush Search pickup AP location hook
; Original:
;   D8D128 A9 9C       LDA #$9C
;   D8D12A 8D 97 0B    STA $0B97
;   D8D12D 4C E7 D1    JMP $D1E7
; ============================================

org $D8D128
    JML AP_RushSearchPickupCheck
    NOP
    NOP
    NOP
    NOP

org $D8D9C7
    JML AP_ShopRushSearchCheck
    NOP

org $D8D95F
    JML AP_ShopRushSearchPurchase
    NOP
    NOP

; ============================================
; Rush plate pickup AP location hooks
; Original plate grant handlers are 11 bytes each:
;   LDA #$xx
;   TSB $0BA4
;   JSR $D1D0
;   JMP $D1E7
; ============================================

org $D8D0D2
    JML AP_RushRPlatePickupCheck
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

org $D8D0E8
    JML AP_RushUPlatePickupCheck
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

org $D8D0FE
    JML AP_RushSPlatePickupCheck
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

org $D8D114
    JML AP_RushHPlatePickupCheck
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

; ============================================
; Rush plate spawn/check AP location hooks
; ============================================

org $D8D0C7
    JML AP_RushRPlateSpawnCheck
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

org $D8D0DD
    JML AP_RushUPlateSpawnCheck
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

org $D8D0F3
    JML AP_RushSPlateSpawnCheck
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

org $D8D109
    JML AP_RushHPlateSpawnCheck
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

; ============================================
; Rush Jet spawn/check AP location hook
; Original:
;   D8D130 AD 99 0B    LDA $0B99
;   D8D133 10 03       BPL $D8D138
;   D8D135 4C DF D1    JMP $D1DF
;   D8D138 60          RTS
; ============================================

org $D8D130
    JML AP_RushJetSpawnCheck
    NOP
    NOP
    NOP
    NOP
    NOP

; ============================================
; Rush Jet pickup AP location hook
; Original:
;   D8D139 A9 9C       LDA #$9C
;   D8D13B 8D 99 0B    STA $0B99
;   D8D13E 4C E7 D1    JMP $D1E7
; ============================================

org $D8D139
    JML AP_RushJetPickupCheck
    NOP
    NOP
    NOP
    NOP

org $D8D9C0
    JML AP_ShopRushJetCheck
    NOP

org $D8D959
    JML AP_ShopRushJetPurchase
    NOP
    NOP

; ============================================
; Freeze Man presence gate.
; Original block:
;   C286ED AD 73 0B    LDA $0B73
;   C286F0 C9 09       CMP #$09
;   C286F2 B0 08       BCS $C286FC
;   C286F4 0A          ASL
;   C286F5 AA          TAX
;   C286F6 BD 83 0B    LDA $0B83,X
;   C286F9 10 01       BPL $C286FC
;   C286FB 60          RTS
; ============================================

org $C286ED
    JML AP_FreezeManPresenceGate
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

org $C35117
    JML AP_BeatEncounterGate
    NOP
    NOP
    NOP
    NOP
    NOP

; ============================================
; Save progress when Beat consumes a whistle
; ============================================

org $C13235
    JSL AP_BeatWhistleConsumedHook
    NOP
    NOP

assert pc() == $C1323B

org $D8CE8D
    JML AP_BeatRewardCheck
    NOP

; ============================================
; Exit Unit spawn/check AP location hook
; $0BA4 bit $20 -> AP_ITEM_FLAGS bit $20
; ============================================

org $D8D063
    JML AP_ExitUnitSpawnCheck
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

org $D8D06E
    JML AP_ExitUnitPickupCheck
    NOP
    NOP
    NOP
    NOP

org $D8D995
    JML AP_ShopExitUnitCheck
    NOP
    NOP
    NOP

org $D8D93F
    JML AP_ShopExitUnitPurchase
    NOP
    NOP

org $C14D8D
    JML AP_ExitUnitRushSearchGate
    NOP
    NOP
    NOP
    NOP
    NOP

; ============================================
; Energy Balancer spawn/check AP location hook
; $0BA4 bit $80 -> AP_ITEM_FLAGS bit $80
; ============================================

org $D8D076
    JML AP_EnergyBalancerSpawnCheck
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

org $D8D081
    JML AP_EnergyBalancerPickupCheck
    NOP
    NOP
    NOP
    NOP

org $D8D9A8
    JML AP_ShopEnergyBalancerCheck
    NOP
    NOP
    NOP

org $D8D949
    JML AP_ShopEnergyBalancerPurchase
    NOP
    NOP

org $C14DAA
    JML AP_EnergyBalancerRushSearchGate
    NOP
    NOP
    NOP
    NOP
    NOP

; ============================================
; Hyper Bolt spawn/check AP location hook
; $0BA4 bit $10 -> AP_ITEM_FLAGS bit $10
; ============================================

org $D8D0A1
    JML AP_HyperBoltSpawnCheck
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

org $D8D0AC
    JML AP_HyperBoltPickupCheck
    NOP
    NOP
    NOP
    NOP

; ============================================
; Hyper Rocket Buster spawn/check AP location hook
; $0BA4 bit $40 -> AP_ITEM_FLAGS bit $40
; ============================================

org $D8D0B4
    JML AP_HyperRocketBusterSpawnCheck
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

org $D8D0BF
    JML AP_HyperRocketBusterPickupCheck
    NOP
    NOP
    NOP
    NOP

org $C14D98
    JML AP_HyperRocketBusterRushSearchGate
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

org $D8D790
    JML AP_ShopHyperRocketBusterSuperAdapterGate
    NOP
    NOP
    NOP
    NOP
    NOP

org $D8D9B7
    JML AP_ShopHyperRocketBusterCheck
    NOP
    NOP
    NOP

org $D8D953
    JML AP_ShopHyperRocketBusterPurchase
    NOP
    NOP

org $C14D72
    JML AP_MegaItemRushSearchCheck
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

org $C00DA8
    JML AP_IntroStageClearCheck
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

org $C00C59
    JML AP_RobotMuseumRouteGate
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

org $C00DD7
    JML AP_RobotMuseumClearCheck
    NOP

; Stage select confirm hook.
; Handles both normal stage confirms and Wily-box confirms.
; Blocks Wily confirm if no AP Wily stage is available.
org $C03504
    JML AP_StageSelectConfirmHook
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP
    NOP

; ============================================
; Normal Robot Master stage confirmation gate.
;
; Original:
;   C034DF 8D 73 0B    STA $0B73
;   C034E2 A9 0A       LDA #$0A
;
; A contains the selected stage ID.
; ============================================

org $C034DF
    JML AP_NormalStageEntryGateHook
    NOP

org $C07B96

AP_PickupCleanupHook:
    ; The original $C108EF cleanup preserves these registers,
    ; so our wrapper must do the same.
    PHP
    REP #$30
    PHA
    PHX
    PHY

    LDA.l AP_ConfigPickupsanity
    BEQ .done

    ; X = byte offset into AP_PickupTable.
    LDX #$0000

.lookup:
    ; Entry +0 = 8-bit stage ID.
    SEP #$20
    LDA.l AP_PickupTable,x

    ; $FF terminates the table.
    CMP #$FF
    BEQ .done

    ; Match current stage.
    LDA.l $7E0B73
    CMP.l AP_PickupTable,x
    BNE .next

    ; Entry +1/+2 = 16-bit vanilla source pointer.
    REP #$20
    LDA $0C
    CMP.l AP_PickupTable+1,x
    BNE .next

    ; Entry +4 = 8-bit bit mask.
    SEP #$20
    LDA.l AP_PickupTable+4,x

    ; Preserve the mask in 16-bit Y.
    REP #$20
    AND #$00FF
    TAY

    ; Entry +3 = 8-bit AP_PICKUP_CHECKS byte offset.
    SEP #$20
    LDA.l AP_PickupTable+3,x

    REP #$20
    AND #$00FF
    TAX

    ; Set the corresponding AP location bit.
    SEP #$20
    TYA
    ORA.l !AP_PICKUP_CHECKS,x
    STA.l !AP_PICKUP_CHECKS,x

    BRA .done

.next:
    ; Each compressed table entry is 5 bytes.
    REP #$20
    TXA
    CLC
    ADC #$0005
    TAX
    BRA .lookup

.done:
    ; Restore the exact register widths required for the
    ; 16-bit values saved above.
    REP #$30
    PLY
    PLX
    PLA
    PLP

    ; Original vanilla cleanup.
    JSL $C108EF
    RTL

assert pc() <= $C07C00

; ============================================
; Small C0-bank helper routines
;
; These stay in bank C0 because they call vanilla RTS routines using JSR.
; Do not move them to bank D8 without adding wrappers.
; ============================================

org $C07C00

AP_StageSelectInitHook:
    ; Preserve the original vanilla call.
    JSR $397E

    ; Preserve A and processor flags returned by vanilla.
    PHP
    REP #$20
    PHA

    SEP #$20

    ; No reason to upload checkpoint graphics when the
    ; checkpoint-selection feature is disabled.
    LDA.l AP_ConfigCheckpointSelection
    BEQ .done

    JSR AP_QueueCheckpointDigitsUpload

.done:
    REP #$20
    PLA
    PLP
    RTS

AP_QueueCheckpointDigitsUpload:
    PHP

    ; Preserve full A and X regardless of their current widths.
    REP #$30
    PHA
    PHX

    SEP #$30

    ; X = current VRAM upload queue offset.
    LDA.l $7E00CB
    TAX

    ; VMAIN setting used by the existing stage-select upload.
    LDA #$80
    STA.l $7E0500,x

    REP #$20

    ; Destination VRAM word address.
    ;
    ; OBJ tiles:
    ;   $9D -> $69D0
    ;   $9E -> $69E0
    ;   $9F -> $69F0
    LDA #$69D0
    STA.l $7E0501,x

    ; Three 8x8 4bpp tiles:
    ; 3 * 32 bytes = $60 bytes.
    LDA #$0060
    STA.l $7E0503,x

    ; Source address in ROM.
    LDA.w #AP_CheckpointDigitGraphics
    STA.l $7E0505,x

    SEP #$20

    ; Source bank.
    LDA #$D8
    STA.l $7E0507,x

    ; One upload-queue entry = 8 bytes.
    TXA
    CLC
    ADC #$08
    STA.l $7E00CB

    ; Restore full registers, then their original width flags.
    REP #$30
    PLX
    PLA
    PLP
    RTS

AP_NormalStageEntryGateHook:
    PHP
    SEP #$30
    PHX

    ; A contains the selected stage ID.
    TAX

    ; Only Robot Master stage IDs 1-8 use Access Codes.
    CPX #$01
    BCC .allow_stage

    CPX #$09
    BCS .allow_stage

    ; Preserve vanilla behavior when the option is disabled.
    LDA.l AP_ConfigRobotMasterAccessCodes
    BEQ .allow_stage

    ; Require the Access Code bit matching stage ID 1-8.
    LDA.l AP_BossBitMaskTable,x
    AND.l !AP_ROBOT_MASTER_ACCESS
    BEQ .deny_stage

.allow_stage:
    ; Restore:
    ;   C034DF  STA $0B73
    ;   C034E2  LDA #$0A
    TXA
    STA.l $7E0B73

    LDA #$0A

    PLX
    PLP
    JML $C034E4

.deny_stage:
    PLX
    PLP
    JML $C034F1

AP_StageSelectPortraitHook:
    PHP
    SEP #$30
    PHX

    ; Original X values are $10,$0E,$0C,$0A,$08,$06,$04,$02.
    ; Convert them to boss index 8 through 1.
    TXA
    LSR
    TAX

    ; Cleared bosses retain the vanilla darkened portrait.
    LDA.l AP_StageSelectBitMaskTable,x
    AND.l !AP_BOSS_FLAGS
    BNE .cleared

    ; Access Codes disabled: show the normal portrait.
    LDA.l AP_ConfigRobotMasterAccessCodes
    BEQ .normal

    ; Access Code owned: show the normal portrait.
    LDA.l AP_StageSelectBitMaskTable,x
    AND.l !AP_ROBOT_MASTER_ACCESS
    BNE .normal

.locked:
    PLX
    PLP

    PHX
    JSR AP_DrawLockedStagePortrait
    PLX
    RTL

.cleared:
    ; With checkpoint selection disabled, preserve the
    ; original vanilla cleared-portrait rendering exactly.
    LDA.l AP_ConfigCheckpointSelection
    BEQ .vanilla_cleared

    ; Checkpoint selector enabled: use our version of the
    ; cleared overlay so the number can appear above it.
    PLX
    PLP

    PHX
    JSR AP_DrawClearedStagePortrait
    PLX
    RTL

.vanilla_cleared:
    PLX
    PLP

    PHX
    JSR $3902
    PLX
    RTL
.normal:
    PLX
    PLP
    RTL

AP_DrawLockedStagePortrait:
    ; This duplicates vanilla $C03902, but fills the portrait with $B03D
    ; instead of the cleared-stage value $200E.
    REP #$30

    ; Get the tilemap-buffer offset for the portrait represented by X.
    LDA $93FD,X
    STA $10

    STZ $14

    ; Set DB to $7F for writes to the stage-select tilemap buffer.
    ; The final PLB restores DB to $80, matching vanilla $C03902.
    PEA $807F
    PLB

.row_loop:
    LDA $10
    CLC
    ADC $14
    TAX

    LDY #$0006

    ; Locked portrait overlay:
    ; tile $03D, palette 4, priority set, vertical flip set.
    LDA #$B03D

.column_loop:
    STA $C000,X
    INX
    INX
    DEY
    BNE .column_loop

    ; Advance one 32-tile tilemap row:
    ; 32 entries × 2 bytes = $40 bytes.
    LDA $14
    CLC
    ADC #$0040
    STA $14

    ; Six rows × $40 bytes = $0180.
    CMP #$0180
    BCC .row_loop

    PLB
    SEP #$30
    RTS

AP_ProcessStageSelectRefresh:
    PHP
    SEP #$30
    PHX
    PHY

    LDA.l !AP_STAGE_SELECT_DIRTY
    BEQ .done

    ; Each bit corresponds to one Robot Master:
    ; bit 0 -> X=$02
    ; bit 1 -> X=$04
    ; ...
    ; bit 7 -> X=$10
    LDX #$00

.check_next:
    LDA.l AP_BitMaskTable,x
    AND.l !AP_STAGE_SELECT_DIRTY
    BEQ .next

    ; Preserve the bit index while converting it to the X value used
    ; by the vanilla portrait-position table.
    PHX

    TXA
    INC
    ASL
    TAX

    JSR AP_ClearUnlockedStagePortrait

    PLX

.next:
    INX
    CPX #$08
    BCC .check_next

    ; We modified $7FC000 directly. Queue that tilemap for upload
    ; without clearing/reconstructing it like $38B7 does.
    JSR AP_QueueStageSelectOverlayUpload

    LDA #$00
    STA.l !AP_STAGE_SELECT_DIRTY

.done:
    PLY
    PLX
    PLP
    RTS

AP_ClearUnlockedStagePortrait:
    ; X = vanilla portrait table index:
    ; $02,$04,$06,$08,$0A,$0C,$0E,$10
    ;
    ; This is the inverse of AP_DrawLockedStagePortrait:
    ; instead of filling the 6x6 rectangle with $B03D,
    ; clear only that rectangle back to $0000.

    REP #$30

    ; Vanilla $C03902 reads $93FD,X with DB=$80.
    ; Use a long address here so we do not depend on DB.
    LDA.l $8093FD,x
    TAX

    LDY #$0006

.row_loop:
    LDA #$0000

    ; Six tilemap entries in this portrait row.
    STA.l $7FC000,x
    STA.l $7FC002,x
    STA.l $7FC004,x
    STA.l $7FC006,x
    STA.l $7FC008,x
    STA.l $7FC00A,x

    ; Next tilemap row = +$40 bytes.
    TXA
    CLC
    ADC #$0040
    TAX

    DEY
    BNE .row_loop

    SEP #$30
    RTS

AP_QueueStageSelectOverlayUpload:
    PHP
    SEP #$30
    PHX

    ; X = current upload queue offset.
    ; LDX has no 24-bit long addressing mode, so load through A.
    LDA.l $7E00CB
    TAX

    REP #$20

    ; Transfer size.
    LDA #$0800
    STA.l $7E0501,x
    STA.l $7E0503,x

    ; Source address = $7F:C000.
    LDA #$C000
    STA.l $7E0505,x

    SEP #$20

    LDA #$80
    STA.l $7E0500,x

    LDA #$7F
    STA.l $7E0507,x

    ; Advance upload queue by one 8-byte entry.
    TXA
    CLC
    ADC #$08
    STA.l $7E00CB

    PLX
    PLP
    RTS

AP_ApplySelectedCheckpoint:
    PHP
    SEP #$30
    PHX

    ; TEMP: Issue #19 prototype.
    ; Wily 4 ($0D) starts at checkpoint 2,
    ; immediately before Wily Machine 7.
    LDA.l $7E0B73
    CMP #$0D
    BEQ .use_wily_4_behavior

    ; Feature disabled: always use the vanilla entrance.
    LDA.l AP_ConfigCheckpointSelection
    BEQ .use_entrance

    ; Checkpoint selection only applies to Robot Master stages 1-8.
    LDA.l $7E0B73

    CMP #$01
    BCC .use_entrance

    CMP #$09
    BCS .use_entrance

    TAX

    ; If checkpoints are allowed in uncleared stages,
    ; there is no boss-clear requirement.
    LDA.l AP_ConfigCheckpointSelectionInUnclearedStages
    BNE .checkpoint_allowed

    ; Otherwise require this Robot Master to have been defeated.
    LDA.l AP_BossBitMaskTable,x
    AND.l !AP_BOSS_FLAGS
    BEQ .use_entrance

.checkpoint_allowed:
    ; Clamp the AP-selected checkpoint to the valid range 0-2.
    LDA.l !AP_SELECTED_CHECKPOINT
    CMP #$03
    BCC .store

.use_entrance:
    LDA #$00
    BRA .store

.use_wily_4_behavior:
    ; Logical Wily E always starts at checkpoint 2.
    LDA.l !AP_SELECTED_WILY_STAGE
    CMP #$05
    BEQ .use_wily_5_checkpoint

    ; Logical Wily D:
    ;   Vanilla = 0
    ;   Split   = 0
    ;   Skip    = 2
    LDA.l AP_ConfigWily4Behavior
    AND #$02
    BRA .store

.use_wily_5_checkpoint:
    LDA #$02

.store:
    STA.l $7E0B74

    PLX
    PLP
    RTS

AP_HandleCheckpointSelection:
    PHP
    SEP #$30
    PHX

    ; Default to no checkpoint number this frame.
    LDA #$00
    STA.l !AP_DRAW_CHECKPOINT_NUMBER

    ; Feature completely disabled.
    LDA.l AP_ConfigCheckpointSelection
    BNE .feature_enabled

    ; Do not leave a stale checkpoint selection around.
    LDA #$00
    STA.l !AP_SELECTED_CHECKPOINT
    BRA .done

.feature_enabled:
    ; $380E returns:
    ;   0   = Wily box
    ;   1-8 = Robot Master stage
    JSR $380E

    ; Reset checkpoint whenever the cursor moves
    ; to a different stage/icon.
    CMP.l !AP_LAST_STAGE_SELECT_ID
    BEQ .same_selection

    STA.l !AP_LAST_STAGE_SELECT_ID

    LDA #$00
    STA.l !AP_SELECTED_CHECKPOINT

    ; Do not process L/R checkpoint input on the same
    ; frame that the cursor moved.
    BRA .done

.same_selection:
    CMP #$00
    BEQ .done       ; Wily box

    TAX

        ; Robot Master stages only.
    CPX #$01
    BCC .done

    CPX #$09
    BCS .done

    ; If Robot Master Access Codes are enabled, checkpoint
    ; selection is only available for stages we can actually enter.
    LDA.l AP_ConfigRobotMasterAccessCodes
    BEQ .stage_accessible

    LDA.l AP_BossBitMaskTable,x
    AND.l !AP_ROBOT_MASTER_ACCESS
    BEQ .done

.stage_accessible:
    ; Optionally allow checkpoint selection before
    ; the Robot Master has been defeated.
    LDA.l AP_ConfigCheckpointSelectionInUnclearedStages
    BNE .checkpoint_allowed

    ; Otherwise require the stage to have been cleared.
    LDA.l AP_BossBitMaskTable,x
    AND.l !AP_BOSS_FLAGS
    BEQ .done

.checkpoint_allowed:
    ; Request checkpoint number drawing after vanilla OAM handling.
    LDA #$01
    STA.l !AP_DRAW_CHECKPOINT_NUMBER

    ; $00A5 = one-frame input
    ; R = $10
    ; L = $20
    LDA $00A5
    AND #$10
    BNE .next_checkpoint

    LDA $00A5
    AND #$20
    BNE .previous_checkpoint

    BRA .done

.next_checkpoint:
    LDA.l !AP_SELECTED_CHECKPOINT
    INC
    CMP #$03
    BCC .store

    LDA #$00
    BRA .store

.previous_checkpoint:
    LDA.l !AP_SELECTED_CHECKPOINT
    BNE .decrement

    LDA #$02
    BRA .store

.decrement:
    DEC

.store:
    STA.l !AP_SELECTED_CHECKPOINT

    ; Keep the sound ID you just selected here.
    LDA #$22
    JSL $C03205

.done:
    PLX
    PLP
    RTS


; ============================================
; Stage exit AP-only boss gate
; Kept in C0 to free space in the D8 AP block.
; ============================================

AP_StageExitAPOnlyBossGate:
    PHP
    SEP #$30
    PHX

    ; If this stage exit came from Exit Unit,
    ; do not send the boss reward check.
    LDA.l !AP_EXIT_UNIT_USED
    BEQ .boss_defeated

    ; Wily stages need to keep AP_EXIT_UNIT_USED set
    ; until AP_WilyStageClearCheck, so it can distinguish
    ; an Exit Unit departure from a real stage clear.
    LDA.l $7E0B73

    CMP #$0A
    BCC .normal_exit_unit

    CMP #$0E
    BCS .normal_exit_unit

    ; Wily 1-4 ($0A-$0D):
    ; preserve AP_EXIT_UNIT_USED for the Wily clear hook.
    PLX
    PLP
    JML $C00DDC


.normal_exit_unit:
    ; Normal Robot Master stage:
    ; this flag has served its purpose, so clear it now.
    LDA #$00
    STA.l !AP_EXIT_UNIT_USED

    PLX
    PLP
    JML $C00DDC


.boss_defeated:
    ; X is stage_id * 2 here.
    ; Record the boss as defeated for AP.
    TXA
    LSR
    TAX

    LDA.l AP_BossBitMaskTable,x
    ORA.l !AP_BOSS_FLAGS
    STA.l !AP_BOSS_FLAGS

    ; SRAM: persist the defeated boss bitmap.
    JSL AP_SaveProgress

    PLX
    PLP

    ; Skip vanilla weapon-get / boss weapon grant.
    JML $C00DDC


assert pc() <= $C07EC0

org $C07EC0

AP_BossRushMarkHook:
    ; This hook is called with JSR from bank C0.
    ; Keep a small C0 wrapper and do the work in expanded bank E0.
    JSL AP_RecordBossRushAndSave
    RTS

AP_BossRushRestoreHook:
    ; Vanilla reaches C076E9 only when starting Wily D
    ; from checkpoint 0.

    ; Split mode (1): restore persistent boss-rush progress.
    LDA.l AP_ConfigWily4Behavior
    DEC A
    BNE .clear

    LDA.l !AP_BOSS_RUSH_FLAGS
    STA $0BA5
    RTS

.clear:
    ; Vanilla behavior for non-Split modes.
    STZ $0BA5
    RTS

AP_StageSelectWilyCycleHook:
    PHP
    SEP #$30

    JSR $381C

    JSR AP_ProcessStageSelectRefresh
    JSR AP_HandleCheckpointSelection

    JSR $380E
    BNE .not_wily_box

    ; Cursor is on Wily box. Request post-OAM draw.
    LDA #$01
    STA.l !AP_DRAW_WILY_NUMBER

    ; $00A5 = one-frame input for R/L/X/A
    ; R = $10, L = $20
    LDA $00A5
    AND #$10
    BNE .cycle_forward

    LDA $00A5
    AND #$20
    BNE .cycle_backward

    BRA .finish_vanilla_input

.not_wily_box:
    ; Do not draw the Wily stage number on normal bosses.
    LDA #$00
    STA.l !AP_DRAW_WILY_NUMBER
    BRA .finish_vanilla_input

.cycle_forward:
    JSL AP_SelectNextAvailableWilyStage
    BRA .cycle_changed

.cycle_backward:
    JSL AP_SelectPreviousAvailableWilyStage

.cycle_changed:
    ; Play cursor/change sound if a Wily stage is selected.
    LDA.l !AP_SELECTED_WILY_STAGE
    BEQ .finish_vanilla_input

    LDA #$40
    JSL $C03205

    BRA .finish_vanilla_input

.finish_vanilla_input:
    PLP

    ; Preserve replaced vanilla behavior and flags for BEQ $C03521.
    LDA $00A6
    AND #$50
    RTL

AP_StageSelectConfirmHook:
    PHP
    SEP #$30
    PHX

    ; Determine whether the selected icon is the Wily box.
    ; A is 0 for Wily, or the normal stage ID for Robot Masters.
    JSR $380E
    BNE .normal_stage

    ; Wily box selected. Require at least one available AP Wily stage.
    JSL AP_HasAnyAvailableWilyStage
    BCC .cancel_confirm

    ; Return the selected Wily stage ID in A.
    JSL AP_GetSelectedWilyStageId

    PLX
    PLP
    JML $C0350F

.normal_stage:
    ; Preserve the normal Robot Master stage ID.
    TAX

    ; Robot Master stage IDs are 1 through 8.
    ; Anything outside that range is allowed defensively.
    CPX #$01
    BCC .allow_normal_stage

    CPX #$09
    BCS .allow_normal_stage

    ; Option disabled: preserve vanilla behavior.
    LDA.l AP_ConfigRobotMasterAccessCodes
    BEQ .allow_normal_stage

    ; Require the Access Code bit corresponding to the stage ID.
    LDA.l AP_BossBitMaskTable,x
    AND.l !AP_ROBOT_MASTER_ACCESS
    BEQ .cancel_confirm

.allow_normal_stage:
    ; Restore the selected stage ID for vanilla:
    ;   C0350F  STA $0B73
    TXA

    PLX
    PLP
    JML $C0350F

.cancel_confirm:
    PLX
    PLP

    ; Return through the normal no-confirm path.
    JML $C03521

AP_DrawClearedStagePortrait:
    REP #$30

    LDA $93FD,X
    TAX

    PEA $807F
    PLB

    LDA #$200E
    STA $C000,X
    STA $C002,X
    STA $C004,X
    STA $C006,X
    STA $C008,X

    LDA #$000E
    STA $C00A,X

    LDY #$0005

.row_loop:
    TXA
    CLC
    ADC #$0040
    TAX

    LDA #$200E
    STA $C000,X
    STA $C002,X
    STA $C004,X
    STA $C006,X
    STA $C008,X
    STA $C00A,X

    DEY
    BNE .row_loop

    PLB
    SEP #$30
    RTS

AP_PostOAMDrawHook:
    PHP
    SEP #$30

    ; Preserve replaced vanilla behavior.
    LDA #$30
    STA $08FF

    LDA #$E0
    STA $08FD

    ; Wily stage number has priority when the Wily box is selected.
    LDA.l !AP_DRAW_WILY_NUMBER
    BEQ .check_checkpoint

    LDA #$00
    STA.l !AP_DRAW_WILY_NUMBER

    JSL AP_DrawSelectedWilyStageNumber
    BRA .done

.check_checkpoint:
    LDA.l !AP_DRAW_CHECKPOINT_NUMBER
    BEQ .done

    LDA #$00
    STA.l !AP_DRAW_CHECKPOINT_NUMBER

    JSL AP_DrawSelectedCheckpointNumber

.done:
    PLP
    RTL

AP_StageSelectNormalFrameHook:
    JSR $381C

    JSR AP_ProcessStageSelectRefresh
    JSR AP_HandleCheckpointSelection

    LDA $00A6
    RTL

AP_MainLoopHook:
    JSR $315A
    INC $00D1

    JSL AP_CheckItemReceiveAndSave
    JSL AP_CheckResourcesAndSave
    JSL AP_UpdateVanillaWilyAvailability

    RTL

assert pc() <= $C08000

org $C00DF8
    JML AP_WilyStageClearCheck
    NOP
    NOP
    NOP

; ============================================
; AP custom routines block
;
; Confirmed free space:
;   file offset 0x18EF15
;   CPU address $D8EF15
;   size 0xFEB
;   fill $FF
;
; Keep all general AP routines in this block.
; ============================================

org $D8EF15

AP_SetStartingResources:
    PHP
    SEP #$20

    LDA.l AP_ConfigStartingLives
    STA.l $7E0B81

    LDA.l AP_ConfigStartingETanks
    STA.l $7E0BA0

    LDA.l AP_ConfigStartingWTanks
    STA.l $7E0BA1

    LDA.l AP_ConfigStartingSTanks
    STA.l $7E0BA2

    LDA.l AP_ConfigStartingBoltsLo
    STA.l $7E0BA6

    LDA.l AP_ConfigStartingBoltsHi
    STA.l $7E0BA7

    ; Initialize permanent inventory not included
    ; in the configured starting resources.
    LDA #$00
    STA.l $7E0BA3  ; Beat
    STA.l $7E0BA4  ; Unique items

    PLP
    RTL

AP_ClearRuntime:
    PHP
    SEP #$30
    PHX

    LDX #$00
    LDA #$00

.clear_loop:
    STA.l !AP_RUNTIME_START,x
    INX
    CPX #$2C
    BNE .clear_loop

    ; Disable saving while runtime state is reinitialized.
    LDA #$00
    STA.l !AP_SAVE_READY
    STA.l !AP_SAVE_READY+1

    ; Restore the starting stage access mask.
    LDA.l AP_ConfigStartingRobotMasterAccess
    STA.l !AP_ROBOT_MASTER_ACCESS

    PLX
    PLP
    RTL

; ============================================
; AP item receive dispatcher
;
; !AP_ITEM_ID_LO     = item id low byte
; !AP_ITEM_ID_HI     = item id high byte
; !AP_EXECUTE_FLAG   = 1 when an item is waiting
; !AP_RECV_INDEX_LO  = received index low byte
; !AP_RECV_INDEX_HI  = received index high byte
; ============================================

AP_CheckItemReceive:
    PHP
    SEP #$30
    PHX

    LDA.l !AP_EXECUTE_FLAG
    BNE +
    JMP .done
+

    ; For now only support IDs $0001-$00FF.
    ; If high byte is nonzero, consume safely.
    LDA.l !AP_ITEM_ID_HI
    BEQ +
    JMP .finish
+

    LDA.l !AP_ITEM_ID_LO

    ; $01-$0B = weapon/Rush table
    CMP #$01
    BCS +
    JMP .finish
+

    CMP #$0C
    BCS +
    JMP .give_weapon_table
+

    ; $0C-$13 = unique item bitfield at $0BA4
    CMP #$14
    BCS +
    JMP .give_unique_bitfield
+

    ; $14 = Proto Shield
    CMP #$14
    BNE +
    JMP .give_proto_shield
+

    ; $15 = Beat
    CMP #$15
    BNE +
    JMP .give_beat
+

    ; $16 = 1-Up
    CMP #$16
    BNE +
    JMP .give_one_up

+

    ; $19 = E-Tank
    CMP #$19
    BNE +
    JMP .give_e_tank
+

    ; $1A = W-Tank
    CMP #$1A
    BNE +
    JMP .give_w_tank
+

    ; $1B = S-Tank
    CMP #$1B
    BNE +
    JMP .give_s_tank
+

    ; $1D = Proto Man Cloud Man clue
    CMP #$1D
    BNE +
    JMP .give_proto_cloud_clue
+

    ; $1E = Proto Man Turbo Man clue
    CMP #$1E
    BNE +
    JMP .give_proto_turbo_clue
+

    ; $1F = Wily 1 Access Code
    CMP #$1F
    BNE +
    JMP .give_wily_1_access
+

    ; $20 = Wily 2 Access Code
    CMP #$20
    BNE +
    JMP .give_wily_2_access
+

    ; $21 = Wily 3 Access Code
    CMP #$21
    BNE +
    JMP .give_wily_3_access
+

    ; $2A = Boss Rush Access Code
    CMP #$2A
    BNE +
    JMP .give_boss_rush_access
+

    ; $22-$29 = Robot Master Access Codes
    CMP #$22
    BCS +
    JMP .finish
+
    CMP #$2A
    BCC +
    JMP .finish
+
    JMP .give_robot_master_access

.give_weapon_table:
    JSL AP_GrantWeaponAndRecordOwnership
    JMP .finish

.give_unique_bitfield:
    ; item_id - $0C gives bit index 0-7
    SEC
    SBC #$0C
    TAX

    LDA.l AP_BitMaskTable,x
    ORA.l $7E0BA4
    STA.l $7E0BA4

    ; If all four plates are owned, grant Super Adapter.
    LDA.l $7E0BA4
    AND #$0F
    CMP #$0F
    BEQ .grant_super_adapter

    JMP .finish

.grant_super_adapter:
    LDA #$9C
    STA.l $7E0B9F

    JMP .finish

.give_proto_shield:
    ; Proto Shield is entry 12 in the equipment table.
    LDA #$0C
    JSL AP_GrantWeaponAndRecordOwnership
    JMP .finish

.give_beat:
    LDA #$84
    STA.l $7E0BA3
    JMP .finish

.give_one_up:
    LDA.l $7E0B81
    CMP #$09
    BCS .resource_finish

    INC
    STA.l $7E0B81
    BRA .resource_finish

.give_e_tank:
    LDA.l $7E0BA0
    CMP #$04
    BCS .resource_finish

    INC $0BA0
    BRA .resource_finish

.give_w_tank:
    LDA.l $7E0BA1
    CMP #$04
    BCS .resource_finish

    INC $0BA1
    BRA .resource_finish

.give_s_tank:
    LDA.l $7E0BA2
    CMP #$01
    BCS .resource_finish

    INC $0BA2

.resource_finish:
    JMP .finish

.give_proto_cloud_clue:
    ; AP owns Proto clue bit 0.
    LDA.l !AP_PROTO_ITEMS
    ORA #$01
    STA.l !AP_PROTO_ITEMS

    ; Also set the vanilla clue bit so the game can use it.
    LDA.l !MM7_PROTO_FLAGS
    ORA #$01
    STA.l !MM7_PROTO_FLAGS

    JMP .finish

.give_proto_turbo_clue:
    ; AP owns Proto clue bit 1.
    LDA.l !AP_PROTO_ITEMS
    ORA #$02
    STA.l !AP_PROTO_ITEMS

    ; Also set the vanilla clue bit so the game can use it.
    LDA.l !MM7_PROTO_FLAGS
    ORA #$02
    STA.l !MM7_PROTO_FLAGS

    JMP .finish

.give_wily_1_access:
    LDA #$01
    BRA .give_wily_access

.give_wily_2_access:
    LDA #$02
    BRA .give_wily_access

.give_wily_3_access:
    LDA #$04
    BRA .give_wily_access

.give_boss_rush_access:
    LDA #$08

.give_wily_access:
    ORA.l !AP_WILY_ACCESS
    STA.l !AP_WILY_ACCESS
    JSR AP_EnsureVanillaWilyAvailable
    JMP .finish

.give_robot_master_access:
    ; Convert receive ID $22-$29 into bit index 0-7.
    SEC
    SBC #$22
    TAX

    ; Save the corresponding Access Code bit.
    LDA.l AP_BitMaskTable,x
    STA.l !AP_TEMP

    ; A duplicate code does not change anything and needs no redraw.
    AND.l !AP_ROBOT_MASTER_ACCESS
    BNE .finish

    ; Add the newly received Access Code.
    LDA.l !AP_TEMP
    ORA.l !AP_ROBOT_MASTER_ACCESS
    STA.l !AP_ROBOT_MASTER_ACCESS

    ; Remember exactly which portrait(s) need to be refreshed.
    ; Use a bitmask so multiple Access Codes received before the
    ; next refresh are not lost.
    LDA.l !AP_TEMP
    ORA.l !AP_STAGE_SELECT_DIRTY
    STA.l !AP_STAGE_SELECT_DIRTY

    JMP .finish

.finish:
    ; Increment 16-bit received index stored as two bytes.
    LDA.l !AP_RECV_INDEX_LO
    INC
    STA.l !AP_RECV_INDEX_LO
    BNE .clear_flag

    LDA.l !AP_RECV_INDEX_HI
    INC
    STA.l !AP_RECV_INDEX_HI

.clear_flag:
    LDA #$00
    STA.l !AP_EXECUTE_FLAG

.done:
    PLX
    PLP
    RTL

AP_InitIntroStageFlag:
    PHP
    SEP #$20

    LDA.l AP_ConfigSkipIntroStage
    BEQ .normal

    ; Skip intro: mark stage cleared.
    STZ $0B79

    ; Also mark Intro Stage Cleared location checked.
    LDA.l !AP_RUSH_FLAGS
    ORA #$04
    STA.l !AP_RUSH_FLAGS

    BRA .done

.normal:
    LDA #$01
    STA $0B79

.done:
    PLP
    RTL

AP_WeaponAddressTable:
    dw $0B85 ; $01 Freeze Cracker
    dw $0B91 ; $02 Danger Wrap
    dw $0B87 ; $03 Thunder Bolt
    dw $0B89 ; $04 Junk Shield
    dw $0B8D ; $05 Slash Claw
    dw $0B93 ; $06 Wild Coil
    dw $0B8F ; $07 Noise Crush
    dw $0B8B ; $08 Scorch Wheel
    dw $0B9B ; $09 Rush Coil
    dw $0B97 ; $0A Rush Search
    dw $0B99 ; $0B Rush Jet
    dw $0B95 ; Proto Shield

AP_EnsureVanillaWilyAvailable:
    ; $0B7C must be nonzero for the vanilla stage-select Wily box setup.
    ; AP_SELECTED_WILY_STAGE remains the AP-owned selected Wily stage.
    LDA.l $7E0B7C
    BNE .done

    LDA #$01
    STA.l $7E0B7C

.done:
    RTS

; ============================================
; Boss defeated/check flag tables and hooks
; ============================================

AP_BossBitMaskTable:
    db $00 ; index 0 unused / unknown
    db $01 ; index 1 = Freeze Man
    db $02 ; index 2 = Cloud Man
    db $04 ; index 3 = Junk Man
    db $08 ; index 4 = Turbo Man
    db $10 ; index 5 = Slash Man
    db $20 ; index 6 = Shade Man
    db $40 ; index 7 = Burst Man
    db $80 ; index 8 = Spring Man

AP_StageSelectBitMaskTable:
    db $00 ; index 0 unused
    db $01 ; X=$02
    db $02 ; X=$04
    db $04 ; X=$06
    db $08 ; X=$08
    db $10 ; X=$0A
    db $20 ; X=$0C
    db $40 ; X=$0E
    db $80 ; X=$10

AP_CheckpointNumberTileTable:
    db $00
    db $9D ; 1
    db $9E ; 2
    db $9F ; 3

AP_LoadBossDefeatedState:
    PHP
    SEP #$30
    PHX

    ; X is stage_id * 2 here.
    TXA
    LSR
    TAX

    LDA.l AP_BossBitMaskTable,x
    AND.l !AP_BOSS_FLAGS
    BEQ .not_defeated

.defeated:
    PLX
    PLP
    SEC
    LDA #$80
    RTL

.not_defeated:
    PLX
    PLP
    CLC
    LDA #$00
    RTL

AP_ProtoCloudMeetingGate:
    PHP
    SEP #$20

    ; If AP already recorded this Proto Man meeting check, skip it.
    LDA.l !AP_PROTO_CHECKS
    AND #$01
    BNE .Skip

    ; Otherwise record the AP check and continue to vanilla meeting/event path.
    LDA.l !AP_PROTO_CHECKS
    ORA #$01
    STA.l !AP_PROTO_CHECKS

    PLP
    JML $C2C4ED

.Skip:
    PLP
    JML $C2C4BF

AP_ProtoTurboMeetingGate:
    PHP
    SEP #$20

    ; If AP already recorded this Proto Man meeting check, skip it.
    LDA.l !AP_PROTO_CHECKS
    AND #$02
    BNE .skip

    ; Otherwise record the AP check and continue to vanilla meeting/event path.
    LDA.l !AP_PROTO_CHECKS
    ORA #$02
    STA.l !AP_PROTO_CHECKS

    PLP
    JML $C2C4ED

.skip:
    PLP
    JML $C2C4BF

AP_ProtoShieldEncounterGate:
    PHP
    SEP #$20

    ; If Proto Shield location is already checked, skip the encounter.
    LDA.l !AP_PROTO_CHECKS
    AND #$04
    BNE .skip

    ; Require both AP Proto clue items.
    ; bit $01 = Cloud clue item received
    ; bit $02 = Turbo clue item received
    LDA.l !AP_PROTO_ITEMS
    AND #$03
    CMP #$03
    BEQ .allow

.skip:
    PLP
    JML $C2C4E5

.allow:
    PLP
    JML $C2C4ED

AP_ProtoShieldRewardCheck:
    PHP
    SEP #$20

    ; Mark Proto Shield location checked.
    ; bit $04 of AP_PROTO_CHECKS.
    LDA.l !AP_PROTO_CHECKS
    ORA #$04
    STA.l !AP_PROTO_CHECKS

    PLP

    ; Skip vanilla Proto Shield grant and continue post-fight flow.
    JML $C37233

AP_WilyUnlockGate:
    ; Wily access is item-gated by AP Wily Access Codes.
    ; Do not unlock vanilla Wily just because all 8 Robot Masters are defeated.
    PHP
    SEP #$20

    LDA.l !AP_WILY_ACCESS
    AND #$0F
    BNE .has_wily_access

.no_wily_access:
    PLP
    JML $C00E08

.has_wily_access:
    PLP
    JML $C00DEC

AP_WilyCapsuleDefeatedHook:
    PHP
    SEP #$20

    ; Preserve replaced vanilla behavior: INC $0BCA
    LDA.l $7E0BCA
    INC
    STA.l $7E0BCA

    ; Mark AP goal complete.
    LDA.l !AP_GOAL_FLAGS
    ORA #$01
    STA.l !AP_GOAL_FLAGS

    ; Preserve replaced vanilla behavior: LDA #$08
    LDA #$08

    PLP
    RTL

AP_RushSearchSpawnCheck:
    PHP
    SEP #$20

    ; If AP already checked Rush Search Location, despawn/skip it.
    LDA.l !AP_RUSH_FLAGS
    AND #$01
    BNE .already_checked

    ; Otherwise allow the object to spawn, even if $0B97 says Rush Search is owned.
    PLP
    RTS

.already_checked:
    PLP
    JML $D8D1DF

AP_RushSearchPickupCheck:
    PHP
    SEP #$20

    LDA.l !AP_RUSH_FLAGS
    ORA #$01
    STA.l !AP_RUSH_FLAGS

    PLP
    JML $D8D1E7

AP_ShopRushSearchCheck:
    PHP
    SEP #$20

    LDA.l !AP_RUSH_FLAGS
    AND #$01
    BNE .already_checked

    PLP
    JML $D8D9CC

.already_checked:
    PLP
    JML $D8D99E

AP_ShopRushSearchPurchase:
    PHP
    SEP #$20

    LDA.l !AP_RUSH_FLAGS
    ORA #$01
    STA.l !AP_RUSH_FLAGS

    PLP
    RTS

AP_RushJetSpawnCheck:
    PHP
    SEP #$20

    LDA.l !AP_RUSH_FLAGS
    AND #$02
    BNE .already_checked

    PLP
    RTS

.already_checked:
    PLP
    JML $D8D1DF

AP_RushJetPickupCheck:
    PHP
    SEP #$20

    LDA.l !AP_RUSH_FLAGS
    ORA #$02
    STA.l !AP_RUSH_FLAGS

    PLP
    JML $D8D1E7

AP_ShopRushJetCheck:
    PHP
    SEP #$20

    LDA.l !AP_RUSH_FLAGS
    AND #$02
    BNE .already_checked

    PLP
    JML $D8D9C5

.already_checked:
    PLP
    JML $D8D99E        ; vanilla unavailable path

AP_ShopRushJetPurchase:
    PHP
    SEP #$20

    LDA.l !AP_RUSH_FLAGS
    ORA #$02
    STA.l !AP_RUSH_FLAGS

    PLP
    RTS

AP_FreezeManPresenceGate:
    PHP
    SEP #$30
    PHX

    LDA.l $7E0B73
    CMP #$09
    BCS .continue

    TAX

    LDA.l AP_BossBitMaskTable,x
    AND.l !AP_BOSS_FLAGS
    BNE .skip_object

.continue:
    PLX
    PLP
    JML $C286FC

.skip_object:
    PLX
    PLP
    JML $C286FB

AP_RushRPlatePickupCheck:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    ORA #$01
    STA.l !AP_ITEM_FLAGS

    PLP
    JSR $D1D0
    JML $D8D1E7

AP_RushUPlatePickupCheck:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    ORA #$02
    STA.l !AP_ITEM_FLAGS

    PLP

    ; Preserve vanilla plate pickup side effect.
    JSR $D1D0

    ; Skip vanilla plate grant and continue normal pickup cleanup.
    JML $D8D1E7

AP_RushSPlatePickupCheck:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    ORA #$04
    STA.l !AP_ITEM_FLAGS

    PLP

    ; Preserve vanilla plate pickup side effect.
    JSR $D1D0

    ; Skip vanilla plate grant and continue normal pickup cleanup.
    JML $D8D1E7

AP_RushHPlatePickupCheck:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    ORA #$08
    STA.l !AP_ITEM_FLAGS

    PLP

    ; Preserve vanilla plate pickup side effect.
    JSR $D1D0

    ; Skip vanilla plate grant and continue normal pickup cleanup.
    JML $D8D1E7

AP_RushRPlateSpawnCheck:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    AND #$01
    BNE .already_checked

    PLP
    RTS

.already_checked:
    PLP
    JML $D8D1DF


AP_RushUPlateSpawnCheck:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    AND #$02
    BNE .already_checked

    PLP
    RTS

.already_checked:
    PLP
    JML $D8D1DF


AP_RushSPlateSpawnCheck:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    AND #$04
    BNE .already_checked

    PLP
    RTS

.already_checked:
    PLP
    JML $D8D1DF


AP_RushHPlateSpawnCheck:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    AND #$08
    BNE .already_checked

    PLP
    RTS

.already_checked:
    PLP
    JML $D8D1DF

AP_ExitUnitPickupCheck:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    ORA #$20
    STA.l !AP_ITEM_FLAGS

    PLP
    JML $D8D1E7

AP_ShopExitUnitCheck:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    AND #$20
    BNE .already_checked

    PLP
    JML $D8D99C

.already_checked:
    PLP
    JML $D8D99E

AP_ShopExitUnitPurchase:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    ORA #$20
    STA.l !AP_ITEM_FLAGS

    PLP
    RTS

AP_EnergyBalancerPickupCheck:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    ORA #$80
    STA.l !AP_ITEM_FLAGS

    PLP
    JML $D8D1E7

AP_ShopEnergyBalancerCheck:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    AND #$80
    BNE .already_checked

    PLP
    JML $D8D9AF

.already_checked:
    PLP
    JML $D8D99E

AP_ShopEnergyBalancerPurchase:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    ORA #$80
    STA.l !AP_ITEM_FLAGS

    PLP
    RTS

AP_HyperBoltPickupCheck:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    ORA #$10
    STA.l !AP_ITEM_FLAGS

    PLP
    JML $D8D1E7

AP_HyperRocketBusterPickupCheck:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    ORA #$40
    STA.l !AP_ITEM_FLAGS

    PLP
    JML $D8D1E7

AP_ShopHyperRocketBusterCheck:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    AND #$40
    BNE .already_checked

    PLP
    JML $D8D9BE

.already_checked:
    PLP
    JML $D8D99E

AP_ShopHyperRocketBusterSuperAdapterGate:
    JML $D8D75F

AP_ShopHyperRocketBusterPurchase:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    ORA #$40
    STA.l !AP_ITEM_FLAGS

    PLP
    RTS

AP_ExitUnitSpawnCheck:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    AND #$20
    BNE .already_checked

    PLP
    RTS

.already_checked:
    PLP
    JML $D8D1DF

AP_ExitUnitRushSearchGate:
    PHP
    SEP #$30

    LDX #$1B

    ; If AP already checked Exit Unit Location, skip it.
    LDA.l !AP_ITEM_FLAGS
    AND #$20
    BNE .already_checked

    ; Otherwise allow the search result.
    PLP
    JML $C14D88

.already_checked:
    PLP
    JML $C14D96

AP_ExitUnitMedalCheck:
    PHP
    SEP #$30
    PHX

    ; Split-mode logical Wily D always has a free Exit Unit.
    JSL AP_IsSplitWilyD
    BCS .has_medal

    ; If option is enabled, allow Exit Unit even if
    ; the current stage has not been cleared.
    LDA.l AP_ConfigExitUnitInUnclearedStages
    BNE .has_medal

    ; Use the actual current stage ID rather than the
    ; vanilla $0B83 offset in X.
    ;
    ; Robot Masters:
    ;   $01-$08
    ;
    ; Wily:
    ;   $0A = Wily 1
    ;   $0B = Wily 2
    ;   $0C = Wily 3
    ;   $0D = Wily 4
    LDA.l $7E0B73

    CMP #$01
    BCC .no_medal

    CMP #$09
    BCC .check_robot_master

    CMP #$0A
    BCC .no_medal

    CMP #$0E
    BCC .check_wily

    ; Any other stage is not considered cleared here.
    BRA .no_medal


.check_robot_master:
    ; Stage ID 1-8 maps directly to AP_BossBitMaskTable.
    TAX

    LDA.l AP_BossBitMaskTable,x
    AND.l !AP_BOSS_FLAGS
    BEQ .no_medal

    BRA .has_medal


.check_wily:
    ; Convert:
    ;   $0A -> index 0 -> bit $01
    ;   $0B -> index 1 -> bit $02
    ;   $0C -> index 2 -> bit $04
    ;   $0D -> index 3 -> bit $08
    SEC
    SBC #$0A
    TAX

    LDA.l AP_BitMaskTable,x
    AND.l !AP_WILY_FLAGS
    BEQ .no_medal


.has_medal:
    ; Mark that this stage exit came from Exit Unit,
    ; not boss defeat.
    LDA #$01
    STA.l !AP_EXIT_UNIT_USED

    ; If this was a paid Exit Unit use, subtract the cost now.
    LDA.l !AP_EXIT_UNIT_PAID_PENDING
    BEQ .finish_success

    LDA #$00
    STA.l !AP_EXIT_UNIT_PAID_PENDING

    REP #$20

    LDA.l $7E0BA6
    SEC
    SBC.l AP_ConfigPaidExitUnitCostLo
    STA.l $7E0BA6

    SEP #$20


.finish_success:
    PLX
    PLP
    JML $C047F0


.no_medal:
    ; Failed activation must never charge the player.
    LDA #$00
    STA.l !AP_EXIT_UNIT_PAID_PENDING

    PLX
    PLP
    JML $C04807


AP_EnergyBalancerSpawnCheck:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    AND #$80
    BNE .already_checked

    PLP
    RTS

.already_checked:
    PLP
    JML $D8D1DF

AP_EnergyBalancerRushSearchGate:
    PHP
    SEP #$30

    LDX #$1D

    ; If AP already checked Energy Balancer Location, skip it.
    LDA.l !AP_ITEM_FLAGS
    AND #$80
    BNE .already_checked

    ; Otherwise allow the search result.
    PLP
    JML $C14D88

.already_checked:
    PLP
    JML $C14DB3


AP_HyperBoltSpawnCheck:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    AND #$10
    BNE .already_checked

    PLP
    RTS

.already_checked:
    PLP
    JML $D8D1DF


AP_HyperRocketBusterSpawnCheck:
    PHP
    SEP #$20

    LDA.l !AP_ITEM_FLAGS
    AND #$40
    BNE .already_checked

    PLP
    RTS

.already_checked:
    PLP
    JML $D8D1DF

AP_HyperRocketBusterRushSearchGate:
    PHP
    SEP #$30

    ; Always use the Hyper Rocket Buster Rush Search result,
    ; even if Super Adapter is not owned.
    LDX #$1C

    ; If AP already checked Hyper Rocket Buster Location, skip it.
    LDA.l !AP_ITEM_FLAGS
    AND #$40
    BNE .already_checked

    ; Otherwise allow the search result.
    PLP
    JML $C14D88

.already_checked:
    PLP
    JML $C14DA8

AP_MegaItemRushSearchCheck:
    PHP
    SEP #$30

    LDA #$01

.loop:
    DEX
    DEX
    BMI .check
    ASL
    BRA .loop

.check:
    STA.l !AP_TEMP

    LDA.l !AP_MEGA_FLAGS
    AND.l !AP_TEMP
    BNE .already_checked

    LDA.l !AP_MEGA_FLAGS
    ORA.l !AP_TEMP
    STA.l !AP_MEGA_FLAGS

    LDX $0000

    PLP
    JML $C14D88

.already_checked:
    PLP
    JML $C14D80

AP_BeatEncounterGate:
    PHP
    SEP #$20

    LDA.l !AP_MISC_FLAGS
    AND #$01
    BNE .already_checked

    PLP
    JML $C35121

.already_checked:
    PLP
    JSL $C108EF
    JML $C35120

AP_BeatRewardCheck:
    PHP
    SEP #$20

    ; Mark Beat Location checked.
    LDA.l !AP_MISC_FLAGS
    ORA #$01
    STA.l !AP_MISC_FLAGS

    PLP

    ; Skip vanilla Beat inventory grant and continue the original sequence.
    JML $D8CE92

AP_IntroStageClearCheck:
    PHP
    SEP #$20

    ; Preserve vanilla behavior: mark Intro Stage cleared.
    STZ $0B79

    ; Mark Intro Stage Cleared location checked.
    LDA.l !AP_RUSH_FLAGS
    ORA #$04
    STA.l !AP_RUSH_FLAGS

    ; Preserve vanilla behavior.
    LDA #$04
    STA $DF

    PLP

    ; Preserve vanilla transition.
    JML $C06739

AP_RobotMuseumRouteGate:
    PHP
    SEP #$30
    PHX

    ; If Mash was already checked, use normal route.
    LDA.l !AP_MISC_FLAGS
    AND #$02        ; $02 = Mash checked
    BNE .normal_route

    ; Count AP defeated Robot Masters.
    LDA.l !AP_BOSS_FLAGS
    STA.l !AP_TEMP

    LDX #$00

.count_loop:
    LDA.l !AP_TEMP
    BEQ .not_enough

    LSR
    STA.l !AP_TEMP

    BCC .next_bit

    INX
    TXA
    CMP.l AP_ConfigRobotMuseumRobotMasters
    BCS .go_robot_museum

.next_bit:
    BRA .count_loop

.go_robot_museum:
    ; Enter Robot Museum normally when skipping is disabled.
    LDA.l AP_ConfigSkipRobotMuseum
    BEQ .enter_robot_museum

    ; Preserve the vanilla state normally updated after Robot Museum.
    INC $0B7A

    ; Automatically mark Mash / Robot Museum location checked.
    LDA.l !AP_MISC_FLAGS
    ORA #$02
    STA.l !AP_MISC_FLAGS

    ; Continue without entering Robot Museum.
    BRA .normal_route

.enter_robot_museum:
    PLX
    PLP
    JML $C00C72

.not_enough:
.normal_route:
    PLX
    PLP
    JML $C00C7E

AP_RobotMuseumClearCheck:
    PHP
    SEP #$20

    ; Preserve vanilla behavior.
    INC $0B7A

    ; Mark Mash / Robot Museum location checked.
    LDA.l !AP_MISC_FLAGS
    ORA #$02
    STA.l !AP_MISC_FLAGS

    PLP

    ; Preserve vanilla branch.
    JML $C00E08

AP_WilyStageClearCheck:
    PHP
    SEP #$20

    ; An Exit Unit departure is NOT a Wily stage clear.
    ;
    ; AP_StageExitAPOnlyBossGate deliberately preserves
    ; this flag for Wily stages so we can detect it here.
    LDA.l !AP_EXIT_UNIT_USED
    BEQ .real_stage_clear

    ; Consume the Exit Unit marker.
    LDA #$00
    STA.l !AP_EXIT_UNIT_USED

    ; Clear the current selection so stage select can
    ; choose/prefer a Wily stage again.
    STA.l !AP_SELECTED_WILY_STAGE

    PLP

    ; Return to stage select without setting AP_WILY_FLAGS
    ; and without advancing vanilla Wily progression.
    JML $C00E08


.real_stage_clear:
    ; Use AP-selected Wily stage, not vanilla $0B7C.
    ; Wily 1/2/3 can now be cleared out of vanilla order.
    LDA.l !AP_SELECTED_WILY_STAGE

    CMP #$01
    BEQ .clear_wily_1

    CMP #$02
    BEQ .clear_wily_2

    CMP #$03
    BEQ .clear_wily_3

    CMP #$04
    BEQ .clear_wily_4

    ; Unknown/no selected Wily stage. Fall back to vanilla behavior.
    PLP
    LDA.l $7E0B7C
    INC
    STA.l $7E0B7C
    JML $C00DFF


.clear_wily_1:
    LDA.l !AP_WILY_FLAGS
    ORA #$01
    STA.l !AP_WILY_FLAGS
    BRA .return_to_stage_select


.clear_wily_2:
    LDA.l !AP_WILY_FLAGS
    ORA #$02
    STA.l !AP_WILY_FLAGS
    BRA .return_to_stage_select


.clear_wily_3:
    LDA.l !AP_WILY_FLAGS
    ORA #$04
    STA.l !AP_WILY_FLAGS
    BRA .return_to_stage_select


.clear_wily_4:
    ; Record Wily 4 as cleared.
    LDA.l !AP_WILY_FLAGS
    ORA #$08
    STA.l !AP_WILY_FLAGS

    ; Split ends logical Wily 4 here, after the boss rush.
    LDA.l AP_ConfigWily4Behavior
    CMP #$01
    BEQ .return_to_stage_select

    ; Vanilla / Skip keep the existing final-stage behavior.
    LDA #$00
    STA.l !AP_SELECTED_WILY_STAGE

    PLP

    LDA.l $7E0B7C
    INC
    STA.l $7E0B7C
    JML $C00DFF


.return_to_stage_select:
    ; Persist progression before returning to stage select.
    JSL AP_SaveProgress

    ; Clear the current selection so stage select can
    ; prefer the next uncleared Wily stage.
    LDA #$00
    STA.l !AP_SELECTED_WILY_STAGE

    PLP

    ; Return to stage select without continuing vanilla Wily progression.
    ; Used by Wily 1-3 and Wily 4 in Split mode.
    JML $C00E08

AP_GetSelectedWilyStageId:
    PHP
    SEP #$20

    ; Keep the player's L/R selection if it is still available.
    LDA.l !AP_SELECTED_WILY_STAGE
    BEQ .choose_first

    JSR AP_IsSelectedWilyStageAvailable
    BCS .use_selected

.choose_first:
    JSR AP_SelectFirstAvailableWilyStage

    LDA.l !AP_SELECTED_WILY_STAGE
    BEQ .no_available_stage

.use_selected:
    LDA.l !AP_SELECTED_WILY_STAGE

    ; Logical Wily 5 reuses physical Wily 4 ($0D).
    CMP #$05
    BNE .normal_stage_id

    LDA #$0D
    BRA .return_stage_id

.normal_stage_id:
    CLC
    ADC #$09

.return_stage_id:
    PLP
    RTL

.no_available_stage:
    ; The confirm hook should prevent this routine from being used when
    ; no AP Wily stage is available. Return 0 as a defensive fallback.
    LDA #$00

    PLP
    RTL

AP_HasAnyAvailableWilyStage:
    PHP
    SEP #$20

    ; Keep the player's L/R selection if it is still available.
    LDA.l !AP_SELECTED_WILY_STAGE
    BEQ .choose_first

    JSR AP_IsSelectedWilyStageAvailable
    BCS .available

.choose_first:
    JSR AP_SelectFirstAvailableWilyStage

    LDA.l !AP_SELECTED_WILY_STAGE
    BEQ .none

.available:
    PLP
    SEC
    RTL

.none:
    PLP
    CLC
    RTL

AP_SelectFirstAvailableWilyStage:
    ; Wily E is the progression target once it becomes available.
    ; Its availability check requires Split mode and the configured
    ; final Wily stage requirement.
    LDA #$05
    STA.l !AP_SELECTED_WILY_STAGE

    JSR AP_IsSelectedWilyStageAvailable
    BCC .check_1

    ; Wily E is available and already selected.
    RTS

.check_1:
    ; Wily 1
    LDA.l !AP_WILY_ACCESS
    AND #$01
    BEQ .check_2

    LDA.l !AP_WILY_FLAGS
    AND #$01
    BNE .check_2

    LDA #$01
    STA.l !AP_SELECTED_WILY_STAGE
    RTS

.check_2:
    ; Wily 2
    LDA.l !AP_WILY_ACCESS
    AND #$02
    BEQ .check_3

    LDA.l !AP_WILY_FLAGS
    AND #$02
    BNE .check_3

    LDA #$02
    STA.l !AP_SELECTED_WILY_STAGE
    RTS

.check_3:
    ; Wily 3
    LDA.l !AP_WILY_ACCESS
    AND #$04
    BEQ .check_4

    LDA.l !AP_WILY_FLAGS
    AND #$04
    BNE .check_4

    LDA #$03
    STA.l !AP_SELECTED_WILY_STAGE
    RTS

.check_4:
    ; Logical Wily 4 is the Boss Rush in Split mode.
    ; In other modes it remains the normal final Wily stage.
    LDA #$04
    STA.l !AP_SELECTED_WILY_STAGE

    JSR AP_IsSelectedWilyStageAvailable
    BCS .done

    ; No uncleared Wily stage is currently available.
    ;
    ; Fall back to any unlocked Wily 1-3 stage,
    ; including stages that have already been cleared.
    ; This allows missed Pickupsanity locations to be revisited.

    LDA.l !AP_WILY_ACCESS
    AND #$01
    BEQ .fallback_2

    LDA #$01
    STA.l !AP_SELECTED_WILY_STAGE
    RTS

.fallback_2:
    LDA.l !AP_WILY_ACCESS
    AND #$02
    BEQ .fallback_3

    LDA #$02
    STA.l !AP_SELECTED_WILY_STAGE
    RTS

.fallback_3:
    LDA.l !AP_WILY_ACCESS
    AND #$04
    BEQ .none

    LDA #$03
    STA.l !AP_SELECTED_WILY_STAGE
    RTS

.none:
    LDA #$00
    STA.l !AP_SELECTED_WILY_STAGE

.done:
    RTS

AP_SelectNextAvailableWilyStage:
    PHX
    PHY
    LDY #$05

.try_next:
    LDA.l !AP_SELECTED_WILY_STAGE
    INC
    CMP #$06
    BCC .store

    LDA #$01

.store:
    STA.l !AP_SELECTED_WILY_STAGE

    JSR AP_IsSelectedWilyStageAvailable
    BCS .done

    DEY
    BNE .try_next

    LDA #$00
    STA.l !AP_SELECTED_WILY_STAGE

.done:
    PLY
    PLX
    RTL

AP_SelectPreviousAvailableWilyStage:
    PHX
    PHY
    LDY #$05

.try_previous:
    LDA.l !AP_SELECTED_WILY_STAGE
    DEC
    BNE .store

    LDA #$05

.store:
    STA.l !AP_SELECTED_WILY_STAGE

    JSR AP_IsSelectedWilyStageAvailable
    BCS .done

    DEY
    BNE .try_previous

    LDA #$00
    STA.l !AP_SELECTED_WILY_STAGE

.done:
    PLY
    PLX
    RTL

AP_IsSelectedWilyStageAvailable:
    LDA.l !AP_SELECTED_WILY_STAGE

    CMP #$01
    BEQ .stage_1

    CMP #$02
    BEQ .stage_2

    CMP #$03
    BEQ .stage_3

    CMP #$04
    BEQ .stage_4

    CMP #$05
    BEQ .stage_5

.unavailable:
    CLC
    RTS

.stage_1:
    ; A cleared Wily stage remains available.
    ; Only the Access Code is required.
    LDA.l !AP_WILY_ACCESS
    AND #$01
    BEQ .unavailable

    SEC
    RTS

.stage_2:
    LDA.l !AP_WILY_ACCESS
    AND #$02
    BEQ .unavailable

    SEC
    RTS

.stage_3:
    LDA.l !AP_WILY_ACCESS
    AND #$04
    BEQ .unavailable

    SEC
    RTS

.stage_4:
    ; In Split mode, logical Wily 4 is the standalone Boss Rush
    ; and is gated by Boss Rush Access Code.
    LDA.l AP_ConfigWily4Behavior
    DEC A
    BNE .stage_4_final_requirement

    LDA.l !AP_WILY_ACCESS
    AND #$08
    BEQ .unavailable

    SEC
    RTS

.stage_4_final_requirement:
    ; Vanilla / Skip: logical Wily 4 is still the final Wily stage,
    ; so use the configured final-stage requirement.
    JSL AP_CheckWily4Requirement
    BCC .unavailable

    SEC
    RTS

.stage_5:
    ; Logical Wily 5 exists only in Split mode.
    LDA.l AP_ConfigWily4Behavior
    DEC A
    BNE .unavailable

    ; Final Wily Stage uses the configured final-stage requirement.
    JSL AP_CheckWily4Requirement
    BCC .unavailable

    SEC
    RTS

AP_CheckWily4Requirement:
    PHP
    SEP #$30

    LDA.l AP_ConfigWily4RequirementType
    CMP #$00
    BEQ .check_wily_stages

    CMP #$01
    BEQ .check_robot_masters

    CMP #$02
    BEQ .goto_weapons

    ; Unknown requirement type: deny.
    PLP
    CLC
    RTL

.goto_weapons:
    JMP .check_weapons

.check_wily_stages:
    LDA.l AP_ConfigWily4WilyStages
    BEQ .allow

    LDA.l !AP_WILY_FLAGS
    AND #$0F
    STA.l !AP_TEMP

    LDX #$00

.count_wily_loop:
    LDA.l !AP_TEMP
    BEQ .compare_wily_count

    LSR
    STA.l !AP_TEMP

    BCC .count_wily_loop

    INX
    BRA .count_wily_loop

.compare_wily_count:
    TXA
    CMP.l AP_ConfigWily4WilyStages
    BCS .allow

    BRA .deny

.check_robot_masters:
    LDA.l AP_ConfigWily4RobotMasters
    BEQ .allow

    LDA.l !AP_BOSS_FLAGS
    STA.l !AP_TEMP

    LDX #$00

.count_robot_masters_loop:
    LDA.l !AP_TEMP
    BEQ .compare_robot_masters_count

    LSR
    STA.l !AP_TEMP

    BCC .count_robot_masters_loop

    INX
    BRA .count_robot_masters_loop

.compare_robot_masters_count:
    TXA
    CMP.l AP_ConfigWily4RobotMasters
    BCS .allow

    BRA .deny

.deny:
    PLP
    CLC
    RTL

.allow:
    PLP
    SEC
    RTL

.check_weapons:
    LDA.l AP_ConfigWily4Weapons
    BNE .count_weapons

    ; Required weapons = 0.
    PLP
    SEC
    RTL

.count_weapons:
    LDX #$00

    LDA.l $7E0B85 ; Freeze Cracker
    BEQ +
    INX
+
    LDA.l $7E0B91 ; Danger Wrap
    BEQ +
    INX
+
    LDA.l $7E0B87 ; Thunder Bolt
    BEQ +
    INX
+
    LDA.l $7E0B89 ; Junk Shield
    BEQ +
    INX
+
    LDA.l $7E0B8D ; Slash Claw
    BEQ +
    INX
+
    LDA.l $7E0B93 ; Wild Coil
    BEQ +
    INX
+
    LDA.l $7E0B8F ; Noise Crush
    BEQ +
    INX
+
    LDA.l $7E0B8B ; Scorch Wheel
    BEQ +
    INX
+

.compare_weapons_count:
    TXA
    CMP.l AP_ConfigWily4Weapons
    BCC .weapons_deny

.weapons_allow:
    PLP
    SEC
    RTL

.weapons_deny:
    PLP
    CLC
    RTL

AP_UpdateVanillaWilyAvailability:
    PHP
    SEP #$20

    ; If vanilla Wily box is already available, nothing to do.
    LDA.l $7E0B7C
    BNE .done

    ; If Wily 4 requirement is met, enable the vanilla Wily box.
    JSL AP_CheckWily4Requirement
    BCC .done

    LDA #$01
    STA.l $7E0B7C

.done:
    PLP
    RTL

AP_DrawSelectedWilyStageNumber:
    PHP
    SEP #$30
    PHX

    ; Ensure a selected Wily stage exists if any Wily stage is available.
    JSL AP_HasAnyAvailableWilyStage
    BCC .hide

    ; X = selected Wily stage: 1-4
    LDA.l !AP_SELECTED_WILY_STAGE
    TAX

    ; slot 124 = $0700 + 4 * 124 = $08F0
    ; high OAM byte = $0900 + floor(124 / 4) = $091F

    LDA.l AP_WilyStageNumberTileTable,x
    STA.l $7E08F2

    LDA #$90
    STA.l $7E08F0 ; X

    LDA #$58
    STA.l $7E08F1 ; Y

    LDA #$3F
    STA.l $7E08F3 ; attrs

    ; Slot 124 uses bits 0-1 of $091F.
    ; Clear only slot 124's high-OAM bits.
    LDA.l $7E091F
    AND #$FC
    STA.l $7E091F

    PLX
    PLP
    RTL

.hide:
    LDA #$E0
    STA.l $7E08F1

    PLX
    PLP
    RTL

AP_WilyStageNumberTileTable:
    db $00
    db $25
    db $26
    db $27
    db $28
    db $29

AP_DrawSelectedCheckpointNumber:
    PHP
    SEP #$30
    PHX

    ; Checkpoint values are 0-2, displayed as 1-3:
    ;   0 = entrance  -> 1
    ;   1 = midpoint  -> 2
    ;   2 = pre-boss -> 3
    LDA.l !AP_SELECTED_CHECKPOINT
    INC
    TAX

    LDA.l AP_CheckpointNumberTileTable,x
    STA.l $7E08F2

    ; Convert selected stage ID 1-8 to the X index used
    ; by the vanilla portrait-position table:
    ;   1 -> $02
    ;   2 -> $04
    ;   ...
    ;   8 -> $10
    LDA.l !AP_LAST_STAGE_SELECT_ID
    ASL
    TAX

    ; $8093FD,X = byte offset of the portrait's upper-left
    ; tile inside the 32x32 tilemap.
    REP #$20
    LDA.l $8093FD,x
    PHA

    ; --------------------------------------------
    ; X coordinate
    ;
    ; Tilemap entries are 2 bytes each.
    ; offset & $003E gives the horizontal byte
    ; position within the 32-tile row.
    ;
    ; *4 converts that to pixels.
    ;
    ; Portrait is 6 tiles wide:
    ; top-right tile = left + 5 tiles = +40 pixels.
    ; --------------------------------------------
    AND #$003E
    ASL
    ASL
    CLC
    ADC #$0028

    SEP #$20
    STA.l $7E08F0

    ; --------------------------------------------
    ; Y coordinate
    ;
    ; One tilemap row = $40 bytes.
    ; Dividing the row portion by 8 converts it
    ; directly to an 8-pixel screen coordinate.
    ; --------------------------------------------
    REP #$20
    PLA

    AND #$07C0
    LSR
    LSR
    LSR

    SEP #$20
    STA.l $7E08F1

    LDA #$30
    STA.l $7E08F3

    ; Slot 124 high-OAM bits.
    LDA.l $7E091F
    AND #$FC
    STA.l $7E091F

    PLX
    PLP
    RTL

AP_ExitUnitDisplayGate:
    PHP
    SEP #$20

    ; Split-mode logical Wily D always shows a free Exit Unit.
    JSL AP_IsSplitWilyD
    BCS .real_exit_unit

    ; Real Exit Unit owned?
    LDA.l $7E0BA4
    BIT #$20
    BNE .real_exit_unit

    ; No real item. Is the paid feature enabled?
    LDA.l AP_ConfigPaidExitUnit
    BEQ .hidden

    ; Paid version:
    ; draw the configured cost underneath the Exit Unit.
    JSR AP_DrawPaidExitCost

    PLP
    JML $C04E4C

.real_exit_unit:
    ; Real Exit Unit does not display a bolt cost.
    JSR AP_ClearPaidExitCost

    PLP

    JML $C04E4C

.hidden:
    ; Neither real nor paid Exit Unit.
    JSR AP_ClearPaidExitCost

    PLP
    JML $C04E51

AP_DrawPaidExitCost:
    PHP

    ; Keep the bolt graphics loaded while the paid Exit Unit
    ; display is active.
    JSR AP_QueuePaidExitBoltUpload

    ; Preserve full A and X.
    REP #$30
    PHA
    PHX

    ; Paid Exit Unit cost is stored little-endian:
    ;   AP_ConfigPaidExitUnitCostLo
    ;   AP_ConfigPaidExitUnitCostHi
    ;
    ; A = configured 16-bit cost, range 0-999.
    LDA.l AP_ConfigPaidExitUnitCostLo

    ; ----------------------------------------
    ; Hundreds
    ; ----------------------------------------

    LDX #$0000

.hundreds_loop:
    CMP #$0064
    BCC .hundreds_done

    SEC
    SBC #$0064
    INX
    BRA .hundreds_loop

.hundreds_done:
    ; Preserve remainder for tens/ones.
    PHA

    ; Top half of hundreds digit:
    ; tile $10 + digit, palette/attributes $30.
    TXA
    CLC
    ADC #$3010
    STA.l $7FAD30

    ; Bottom half:
    ; tile $20 + digit.
    TXA
    CLC
    ADC #$3020
    STA.l $7FAD70

    ; Restore remainder (0-99).
    PLA

    ; ----------------------------------------
    ; Tens
    ; ----------------------------------------

    LDX #$0000

.tens_loop:
    CMP #$000A
    BCC .tens_done

    SEC
    SBC #$000A
    INX
    BRA .tens_loop

.tens_done:
    ; Preserve ones remainder.
    PHA

    ; Top half of tens digit.
    TXA
    CLC
    ADC #$3010
    STA.l $7FAD32

    ; Bottom half.
    TXA
    CLC
    ADC #$3020
    STA.l $7FAD72

    ; A = ones digit, 0-9.
    PLA

    ; ----------------------------------------
    ; Ones
    ; ----------------------------------------

    PHA

    ; Top half.
    CLC
    ADC #$3010
    STA.l $7FAD34

    PLA

    ; Bottom half.
    CLC
    ADC #$3020
    STA.l $7FAD74

    ; ----------------------------------------
    ; Bolt graphics are uploaded into BG VRAM by
    ; AP_QueuePaidExitBoltUpload:
    ;
    ;   $2DE0 -> tile $1DE -> $39DE
    ;   $2DF0 -> tile $1DF -> $39DF
    ;   $2EE0 -> tile $1EE -> $39EE
    ;   $2EF0 -> tile $1EF -> $39EF
    ; ----------------------------------------

    LDA #$39DE
    STA.l $7FAD36

    LDA #$39DF
    STA.l $7FAD38

    LDA #$39EE
    STA.l $7FAD76

    LDA #$39EF
    STA.l $7FAD78

    PLX
    PLA
    PLP
    RTS

AP_ClearPaidExitCost:
    PHP
    REP #$20
    PHA

    ; $2000 is the blank tilemap entry used in
    ; this empty region of the pause menu.

    LDA #$2000

    STA.l $7FAD30
    STA.l $7FAD32
    STA.l $7FAD34
    STA.l $7FAD36
    STA.l $7FAD38

    STA.l $7FAD70
    STA.l $7FAD72
    STA.l $7FAD74
    STA.l $7FAD76
    STA.l $7FAD78

    PLA
    PLP
    RTS

AP_QueuePaidExitBoltUpload:
    PHP

    ; Preserve full A and X regardless of current widths.
    REP #$30
    PHA
    PHX

    SEP #$30

    ; Current VRAM upload queue offset.
    LDA.l $7E00CB
    TAX

    ; ============================================
    ; Top half of bolt:
    ;   C6 -> VRAM $2DE0
    ;   C7 -> VRAM $2DF0
    ;
    ; Two 8x8 4bpp tiles = $40 bytes.
    ; ============================================

    LDA #$80
    STA.l $7E0500,x

    REP #$20

    LDA #$2DE0
    STA.l $7E0501,x

    LDA #$0040
    STA.l $7E0503,x

    LDA.w #AP_PaidExitBoltGraphicsTop
    STA.l $7E0505,x

    SEP #$20

    LDA #$D8
    STA.l $7E0507,x

    ; Move to next 8-byte queue entry.
    TXA
    CLC
    ADC #$08
    TAX

    ; ============================================
    ; Bottom half of bolt:
    ;   D6 -> VRAM $2EE0
    ;   D7 -> VRAM $2EF0
    ; ============================================

    LDA #$80
    STA.l $7E0500,x

    REP #$20

    LDA #$2EE0
    STA.l $7E0501,x

    LDA #$0040
    STA.l $7E0503,x

    LDA.w #AP_PaidExitBoltGraphicsBottom
    STA.l $7E0505,x

    SEP #$20

    LDA #$D8
    STA.l $7E0507,x

    ; Two queue entries consumed = $10 bytes total.
    TXA
    CLC
    ADC #$08
    STA.l $7E00CB

    ; Restore registers and original widths.
    REP #$30
    PLX
    PLA
    PLP
    RTS

AP_CheckExitUnitAccess:
    PHP
    SEP #$20

    ; Every activation attempt starts as non-paid.
    ; Set this again below only if paid access is actually granted.
    LDA #$00
    STA.l !AP_EXIT_UNIT_PAID_PENDING

    ; Split-mode logical Wily D always allows a free Exit Unit.
    JSL AP_IsSplitWilyD
    BCS .allow

    ; If the real Exit Unit item is owned, allow for free.
    LDA.l $7E0BA4
    BIT #$20
    BNE .allow

    ; If paid Exit Unit is disabled, deny.
    LDA.l AP_ConfigPaidExitUnit
    BEQ .deny

    ; Compare current bolts with paid Exit Unit cost.
    REP #$20

    LDA.l $7E0BA6
    CMP.l AP_ConfigPaidExitUnitCostLo
    BCC .deny_16

    ; Enough bolts. Mark pending paid use, but do not subtract yet.
    SEP #$20
    LDA #$01
    STA.l !AP_EXIT_UNIT_PAID_PENDING
    BRA .allow

.deny_16:
    SEP #$20
    BRA .deny

.allow:
    PLP
    SEC
    RTL

.deny:
    PLP
    CLC
    RTL

AP_CheckpointDigitGraphics:
    ; Tile $9D - "1"
    db $18,$00,$24,$18,$44,$38,$24,$18
    db $24,$18,$24,$18,$42,$3C,$7E,$00
    db $00,$00,$00,$18,$00,$38,$00,$18
    db $00,$18,$00,$18,$00,$3C,$00,$00

    ; Tile $9E - "2"
    db $3C,$00,$42,$3C,$99,$66,$99,$66
    db $72,$0C,$66,$18,$81,$7E,$FF,$00
    db $00,$00,$00,$3C,$00,$66,$08,$6E
    db $00,$0C,$20,$38,$00,$7E,$00,$00

    ; Tile $9F - "3"
    db $3C,$00,$42,$3C,$99,$66,$F3,$0C
    db $99,$66,$99,$66,$42,$3C,$3C,$00
    db $00,$00,$00,$3C,$00,$66,$00,$0C
    db $00,$66,$00,$66,$00,$3C,$00,$00

; ============================================
; Paid Exit Unit bolt graphics
;
; Original vanilla 16x16 bolt OBJ:
;
;   C6 C7
;   D6 D7
;
; Uploaded into unused pause-menu BG VRAM:
;
;   $2DE0 $2DF0
;   $2EE0 $2EF0
; ============================================

AP_PaidExitBoltGraphicsTop:

    ; Tile C6 -> BG VRAM $2DE0
    db $00,$00,$00,$00,$00,$00,$01,$01
    db $03,$03,$7F,$7E,$AB,$D6,$FF,$AA
    db $00,$00,$00,$00,$00,$00,$01,$01
    db $03,$03,$7F,$7F,$FE,$FE,$AA,$AA

    ; Tile C7 -> BG VRAM $2DF0
    db $00,$00,$00,$00,$F8,$F8,$B4,$6C
    db $EE,$DE,$D6,$B6,$EB,$AF,$F7,$B9
    db $00,$00,$00,$00,$F8,$F8,$FC,$FC
    db $FE,$FE,$FA,$F2,$B1,$A1,$A1,$A1


AP_PaidExitBoltGraphicsBottom:

    ; Tile D6 -> BG VRAM $2EE0
    db $AB,$FE,$D6,$FF,$7E,$7F,$03,$03
    db $01,$01,$00,$00,$00,$00,$00,$00
    db $FF,$FF,$FF,$FF,$7F,$7F,$03,$03
    db $01,$01,$00,$00,$00,$00,$00,$00

    ; Tile D7 -> BG VRAM $2EF0
    db $F7,$B9,$AB,$EF,$96,$F6,$CE,$FE
    db $E4,$FC,$F8,$F8,$00,$00,$00,$00
    db $E1,$E1,$F1,$E1,$FA,$F2,$FE,$FE
    db $FC,$FC,$F8,$F8,$00,$00,$00,$00

; ============================================
; Pickupsanity location table
;
; Entry format (5 bytes):
;   db stage ID
;   dw vanilla source pointer
;   db AP_PICKUP_CHECKS byte offset
;   db bit mask
; ============================================

AP_PickupTable:

    ; ----------------------------------------
    ; Spring Man - stage $08
    ; ----------------------------------------

    ; Location 0 - Large Bolt
    db $08
    dw $F500
    db $00, $01

    ; Location 1 - Large Health Capsule 1
    db $08
    dw $F588
    db $00, $02

    ; Location 3 - Large Energy Capsule
    db $08
    dw $F5E8
    db $00, $08

    ; Location 6 - Large Health Capsule 2
    db $08
    dw $F788
    db $00, $40


    ; ----------------------------------------
    ; Freeze Man - stage $01
    ; ----------------------------------------

    ; Location 7 - Large Energy Capsule
    db $01
    dw $F588
    db $00, $80

    ; Location 8 - Large Health Capsule
    db $01
    dw $F5A0
    db $01, $01


    ; ----------------------------------------
    ; Slash Man - stage $05
    ; ----------------------------------------

    ; Location 10 - Large Health Capsule 1
    db $05
    dw $F540
    db $01, $04

    ; Location 11 = E-Tank $BA9 - tracked table

    ; Location 12 - Large Health Capsule 2
    db $05
    dw $F628
    db $01, $10


    ; ----------------------------------------
    ; Cloud Man - stage $02
    ; ----------------------------------------

    ; Location 13 - Large Health Capsule 1
    db $02
    dw $F5C0
    db $01, $20

    ; Locations 14/15 = 1-Ups - tracked table

    ; Location 16 - Large Health Capsule 2
    db $02
    dw $F698
    db $02, $01

    ; Location 17 - Large Bolt
    db $02
    dw $F738
    db $02, $02


    ; ----------------------------------------
    ; Junk Man - stage $03
    ; ----------------------------------------

    ; Location 18 - Large Bolt
    db $03
    dw $F520
    db $02, $04

    ; Location 19 - Large Health Capsule 1
    db $03
    dw $F6A0
    db $02, $08

    ; Location 20 = 1-Up - tracked table

    ; Location 21 - Large Energy Capsule
    db $03
    dw $F7F0
    db $02, $20


    ; ----------------------------------------
    ; Turbo Man - stage $04
    ; ----------------------------------------

    ; Location 22 - Large Health Capsule 1
    db $04
    dw $F5C8
    db $02, $40

    ; Location 23 = 1-Up - tracked table

    ; Location 24 - Large Health Capsule 2
    db $04
    dw $F710
    db $03, $01

    ; Location 25 = E-Tank - tracked table


    ; ----------------------------------------
    ; Burst Man - stage $07
    ; ----------------------------------------

    ; Locations 26-28 = tracked table

    ; Location 29 - Large Health Capsule 1
    db $07
    dw $F638
    db $03, $20

    ; Location 30 - Large Energy Capsule
    db $07
    dw $F6B8
    db $03, $40

    ; Location 31 - Large Health Capsule 2
    db $07
    dw $F780
    db $03, $80


    ; ----------------------------------------
    ; Shade Man - stage $06
    ; ----------------------------------------

    ; Location 32 - Large Bolt
    db $06
    dw $F540
    db $04, $01

    ; Location 33 - Large Health Capsule 1
    db $06
    dw $F698
    db $04, $02

    ; Location 34 = 1-Up - tracked table

    ; Location 35 - Large Health Capsule 2
    db $06
    dw $F710
    db $04, $08

    ; Location 36 = 1-Up - tracked table


    ; ----------------------------------------
    ; Wily 1 - stage $0A
    ; ----------------------------------------

    ; Location 37 - Large Bolt
    db $0A
    dw $F528
    db $04, $20

    ; Location 38 - Large Energy
    db $0A
    dw $F580
    db $04, $40

    ; Location 39 = 1-Up - tracked table

    ; Location 40 - Large Health Capsule 1
    db $0A
    dw $F5D8
    db $05, $01

    ; Location 41 - Large Health Capsule 2
    db $0A
    dw $F690
    db $05, $02

    ; Location 42 = E-Tank - tracked table


    ; ----------------------------------------
    ; Wily 2 - stage $0B
    ; ----------------------------------------

    ; Location 43 - Large Bolt
    db $0B
    dw $F500
    db $05, $08

    ; Location 44 - Large Health Capsule 1
    db $0B
    dw $F5A8
    db $05, $10

    ; Location 45 = 1-Up - tracked table

    ; Location 46 - Large Health Capsule 2
    db $0B
    dw $F5F8
    db $05, $40

    ; Location 47 - Small Health Capsule 1
    db $0B
    dw $F648
    db $05, $80

    ; Location 48 - Small Health Capsule 2
    db $0B
    dw $F650
    db $06, $01

    ; Location 49 - Small Health Capsule 3
    db $0B
    dw $F658
    db $06, $02

    ; Location 50 - Large Health Capsule 3
    db $0B
    dw $F748
    db $06, $04

    ; Location 51 - Large Energy Capsule
    db $0B
    dw $F7D0
    db $06, $08

    ; Location 52 - Large Health Capsule 4
    db $0B
    dw $F7E8
    db $06, $10


    ; ----------------------------------------
    ; Wily 3 - stage $0C
    ; ----------------------------------------

    ; Location 53 - Large Bolt 1
    db $0C
    dw $F560
    db $06, $20

    ; Location 54 - Large Bolt 2
    db $0C
    dw $F558
    db $06, $40

    ; Location 55 - Large Health Capsule 1
    db $0C
    dw $F580
    db $06, $80

    ; Locations 56-61 = tracked table

    ; Location 62 - Large Health Capsule 2
    db $0C
    dw $F778
    db $07, $40

    ; Location 63 = E-Tank 2 - tracked table

    ; ----------------------------------------
    ; Wily 4 - stage $0D
    ; ----------------------------------------

    ; Location 64 - Large Bolt 1
    db $0D
    dw $F528
    db $08, $01

    ; Location 65 - Large Bolt 2
    db $0D
    dw $F530
    db $08, $02

    ; Location 66 - Large Bolt 3
    db $0D
    dw $F540
    db $08, $04

    ; Location 67 = W-Tank $BA9 - tracked table
    ; Location 68 = 1-Up $BAA - tracked table

    ; Location 69 - Large Bolt 4
    db $0D
    dw $F518
    db $08, $20

    ; Location 70 - Large Bolt 5
    db $0D
    dw $F510
    db $08, $40

    ; Location 71 - Large Bolt 6
    db $0D
    dw $F508
    db $08, $80

    ; End of table.
    db $FF
    dw $0000
    db $00, $00

; ============================================
; Pickupsanity tracked pickup table
;
; Used by 1-Ups / tanks tracked through $0BA8-$0BAF.
;
; Entry format (4 bytes):
;   db stage ID
;   db $BAx index ($BA8 + index)
;   db AP_PICKUP_CHECKS byte offset
;   db bit mask
; ============================================

AP_TrackedPickupTable:

    ; Spring Man - stage $08
    ; Location 2 - 1-Up 1 - $BA9
    db $08, $01, $00, $04

    ; Location 4 - 1-Up 2 - $BAA
    db $08, $02, $00, $10

    ; Location 5 - E-Tank - $BAB
    db $08, $03, $00, $20


    ; Freeze Man - stage $01
    ; Location 9 - E-Tank - $BAA
    db $01, $02, $01, $02


    ; Slash Man - stage $05
    ; Location 11 - E-Tank - $BA9
    db $05, $01, $01, $08


    ; Cloud Man - stage $02
    ; Location 14 - 1-Up 1 - $BA9
    db $02, $01, $01, $40

    ; Location 15 - 1-Up 2 - $BAA
    db $02, $02, $01, $80


    ; Junk Man - stage $03
    ; Location 20 - 1-Up - $BA9
    db $03, $01, $02, $10


    ; Turbo Man - stage $04
    ; Location 23 - 1-Up - $BA9
    db $04, $01, $02, $80

    ; Location 25 - E-Tank - $BAA
    db $04, $02, $03, $02


    ; Burst Man - stage $07
    ; Location 26 - 1-Up 1 - $BAB
    db $07, $03, $03, $04

    ; Location 27 - E-Tank - $BA9
    db $07, $01, $03, $08

    ; Location 28 - 1-Up 2 - $BAA
    db $07, $02, $03, $10


    ; Shade Man - stage $06
    ; Location 34 - 1-Up 1 - $BA9
    db $06, $01, $04, $04

    ; Location 36 - 1-Up 2 - $BAA
    db $06, $02, $04, $10


    ; ----------------------------------------
    ; Wily 1 - stage $0A
    ; ----------------------------------------

    ; Location 39 - 1-Up - $BAA
    db $0A, $02, $04, $80

    ; Location 42 - E-Tank - $BAB
    db $0A, $03, $05, $04


    ; ----------------------------------------
    ; Wily 2 - stage $0B
    ; ----------------------------------------

    ; Location 45 - 1-Up - $BAA
    db $0B, $02, $05, $20


    ; ----------------------------------------
    ; Wily 3 - stage $0C
    ; ----------------------------------------

    ; Location 56 - 1-Up 1 - $BA9
    db $0C, $01, $07, $01

    ; Location 57 - 1-Up 2 - $BAA
    db $0C, $02, $07, $02

    ; Location 58 - E-Tank 1 - $BAB
    db $0C, $03, $07, $04

    ; Location 59 - S-Tank - $BAF
    db $0C, $07, $07, $08

    ; Location 60 - W-Tank - $BAC
    db $0C, $04, $07, $10

    ; Location 61 - 1-Up 3 - $BAE
    db $0C, $06, $07, $20

    ; Location 63 - E-Tank 2 - $BAD
    db $0C, $05, $07, $80

    ; ----------------------------------------
    ; Wily 4 - stage $0D
    ; ----------------------------------------

    ; Location 67 - W-Tank - $BA9
    db $0D, $01, $08, $08

    ; Location 68 - 1-Up - $BAA
    db $0D, $02, $08, $10

    ; End of tracked pickup table.
    db $FF, $00, $00, $00


; ------------------------------------------------
; AP_FindTrackedPickup
;
; Input:
;   Y = vanilla $BAx index
;       1 -> $BA9
;       2 -> $BAA
;       3 -> $BAB
;       ...
;
; Output:
;   Carry set   = found
;   Carry clear = not found
;
;   On success:
;       X = byte offset into AP_TrackedPickupTable
;
; A/X/Y must be 16-bit on entry.
; A is returned 16-bit.
; ------------------------------------------------

AP_FindTrackedPickup:
    ; When Pickupsanity is disabled, no vanilla pickup
    ; should be treated as an AP location.
    LDA.l AP_ConfigPickupsanity
    BEQ .not_found

    LDX #$0000

.loop:
    ; Entry +0 = stage ID.
    SEP #$20
    LDA.l AP_TrackedPickupTable,x

    ; $FF terminates the table.
    CMP #$FF
    BEQ .not_found

    ; Match current stage.
    LDA.l $7E0B73
    CMP.l AP_TrackedPickupTable,x
    BNE .next

    ; Entry +1 = vanilla $BAx index.
    TYA
    CMP.l AP_TrackedPickupTable+1,x
    BEQ .found

.next:
    ; Each compressed entry is 4 bytes.
    REP #$20
    TXA
    CLC
    ADC #$0004
    TAX
    BRA .loop

.found:
    REP #$20
    SEC
    RTS

.not_found:
    REP #$20
    CLC
    RTS

AP_TrackedPickupMarkHook:
    ; Reproduce vanilla:
    ;   TAX
    ;   INC $0BA8,X
    TAX
    INC $0BA8,x

    ; Preserve flags produced by vanilla INC.
    PHP

    REP #$30
    PHA
    PHX
    PHY

    ; Y = vanilla $BAx index:
    ;   1 = $BA9
    ;   2 = $BAA
    ;   3 = $BAB
    ;   ...
    TXA
    AND #$00FF
    TAY

    ; Default: not a new AP location.
    SEP #$20
    LDA #$00
    STA.l !AP_PICKUP_NEW_CHECK

    ; Lookup expects 16-bit A/X/Y.
    REP #$20
    JSR AP_FindTrackedPickup
    BCC .done

    ; Entry +3 = bit mask.
    SEP #$20
    LDA.l AP_TrackedPickupTable+3,x

    ; Preserve mask in Y.
    REP #$20
    AND #$00FF
    TAY

    ; Entry +2 = AP_PICKUP_CHECKS byte offset.
    SEP #$20
    LDA.l AP_TrackedPickupTable+2,x

    REP #$20
    AND #$00FF
    TAX

    SEP #$20

    ; If clear before this collection, this is the
    ; first AP collection.
    TYA
    AND.l !AP_PICKUP_CHECKS,x
    BNE .already_checked

    LDA #$01
    STA.l !AP_PICKUP_NEW_CHECK

.already_checked:
    ; Mark AP location checked.
    TYA
    ORA.l !AP_PICKUP_CHECKS,x
    STA.l !AP_PICKUP_CHECKS,x

.done:
    REP #$30
    PLY
    PLX
    PLA

    ; Restore flags produced by vanilla INC.
    PLP
    RTL

AP_OneUpPickupGrantHook:
    ; Vanilla has already verified lives < 9.
    ;
    ; First collection of a tracked Pickupsanity 1-Up:
    ;   suppress the vanilla life.
    ;
    ; Later collections:
    ;   grant the vanilla life normally.

    PHP

    ; Preserve X/Y because the replaced vanilla
    ; instructions did not modify them.
    REP #$30
    PHX
    PHY

    ; Determine vanilla $BAx index from active object.
    SEP #$30

    LDA $0B
    LSR
    LSR
    LSR
    LSR
    AND #$07
    TAY

    ; Lookup expects 16-bit A/X/Y.
    REP #$30
    JSR AP_FindTrackedPickup
    BCC .grant

    ; Entry +3 = bit mask.
    SEP #$20
    LDA.l AP_TrackedPickupTable+3,x

    ; Preserve mask in Y.
    REP #$20
    AND #$00FF
    TAY

    ; Entry +2 = AP_PICKUP_CHECKS byte offset.
    SEP #$20
    LDA.l AP_TrackedPickupTable+2,x

    REP #$20
    AND #$00FF
    TAX

    SEP #$20

    ; If the AP bit is still clear, this is the
    ; first collection. The later $56E5 path sets it.
    TYA
    AND.l !AP_PICKUP_CHECKS,x
    BEQ .skip_grant

.grant:
    SEP #$20

    ; Keep lives within the range supported by the HUD.
    LDA.l $7E0B81
    CMP #$09
    BCS .skip_grant

    INC
    STA.l $7E0B81

.skip_grant:
    REP #$30
    PLY
    PLX

    ; Restore processor state from before hook.
    PLP

    ; Reproduce replaced:
    ;   LDA #$12
    ;
    ; Original site uses 8-bit A.
    SEP #$20
    LDA #$12
    RTL

AP_ETankPickupGrantHook:
    ; First AP collection: don't give vanilla tank,
    ; but still use the normal pickup sound path.
    LDA.l !AP_PICKUP_NEW_CHECK
    BNE .give_sound

    ; Repeat collection: vanilla behavior.
    LDA.l $7E0BA0
    CMP #$04
    BCS .full

    INC
    STA.l $7E0BA0

.give_sound:
    JML $C256DA

.full:
    JML $C256E0


AP_WTankPickupGrantHook:
    LDA.l !AP_PICKUP_NEW_CHECK
    BNE .give_sound

    LDA.l $7E0BA1
    CMP #$04
    BCS .full

    INC
    STA.l $7E0BA1

.give_sound:
    JML $C256DA

.full:
    JML $C256E0


AP_STankPickupGrantHook:
    LDA.l !AP_PICKUP_NEW_CHECK
    BNE .give_sound

    LDA.l $7E0BA2
    BNE .full

    INC
    STA.l $7E0BA2

.give_sound:
    JML $C256DA

.full:
    JML $C256E0

AP_BossRushCompleteHook:
    ; C07A9D already runs with 8-bit A, just like vanilla's LDA #$06.

    ; Only Split mode (1) requests the normal stage-clear state.
    LDA.l AP_ConfigWily4Behavior
    DEC A
    BNE .preserve_vanilla_completion

    LDA #$04
    STA.l $7E00E0

.preserve_vanilla_completion:
    ; Preserve vanilla boss-rush completion state.
    LDA #$06
    STA $01
    STZ $02
    STZ $03

    RTL

assert pc() <= $D8FEA0

org $D8FEA0
AP_ConfigStartingLives:
    db $03
AP_ConfigStartingETanks:
    db $01
AP_ConfigStartingWTanks:
    db $00
AP_ConfigStartingSTanks:
    db $00
AP_ConfigStartingBoltsLo:
    db $01
AP_ConfigStartingBoltsHi:
    db $00
AP_ConfigPaidExitUnit:
    db $00
AP_ConfigPaidExitUnitCostLo:
    db $00
AP_ConfigPaidExitUnitCostHi:
    db $00
AP_ConfigExitUnitInUnclearedStages:
    db $01
AP_ConfigWily4RequirementType:
    db $00
AP_ConfigWily4WilyStages:
    db $03
AP_ConfigWily4RobotMasters:
    db $08
AP_ConfigWily4Weapons:
    db $08
AP_ConfigSkipIntroStage:
    db $01
AP_ConfigSkipRobotMuseum:
    db $01
AP_ConfigRobotMuseumRobotMasters:
    db $04
AP_ConfigRobotMasterAccessCodes:
    db $00
AP_ConfigStartingRobotMasterAccess:
    db $00
AP_ConfigCheckpointSelection:
    db $01
AP_ConfigCheckpointSelectionInUnclearedStages:
    db $01
AP_ConfigWily4Behavior:
    ; 0 = Vanilla
    ; 1 = Split
    ; 2 = Skip
    db $01

AP_ConfigPickupsanity:
    db $00

AP_ConfigPickupsanityPadding:
    db $00

AP_BitMaskTable:
    db $01, $02, $04, $08, $10, $20, $40, $80

assert pc() == $D8FEC0

org $D8FEC0
AP_ROM_AUTH_TOKEN:
    db "MM7AP"
    fillbyte $00
    fill 27

assert pc() == $D8FEE0

; ============================================
; Split-mode Wily D free Exit Unit predicate
;
; Carry set only for logical Wily D in Split mode.
; Physical stage $0D is shared by logical Wily D and Wily E,
; so AP_SELECTED_WILY_STAGE is also required to distinguish them.
; Caller must already be using 8-bit A.
; ============================================

org $D8FEE0

AP_IsSplitWilyD:
    LDA.l AP_ConfigWily4Behavior
    DEC A
    BNE .no

    LDA.l $7E0B73
    CMP #$0D
    BNE .no

    LDA.l !AP_SELECTED_WILY_STAGE
    CMP #$04
    BNE .no

    SEC
    RTL

.no:
    CLC
    RTL

assert pc() <= $D8FF00

; Dedicated bank for AP save/load routines.
; Original ROM ends at $DFFFFF.
org $E00000

AP_RecordBossRushAndSave:
    ; The caller supplies an 8-bit boss-rematch mask in A.
    ; Preserve vanilla Boss Rush completion tracking.
    TSB $0BA5

    ; Track this rematch in AP-owned WRAM and persist it.
    ORA.l !AP_BOSS_RUSH_FLAGS
    STA.l !AP_BOSS_RUSH_FLAGS
    JSL AP_SaveProgress
    RTL

AP_LoadBossFlags:
    PHP
    REP #$20
    PHA
    SEP #$20

    ; Check "MM7S" signature.
    LDA.l $306000
    CMP #$4D
    BNE .invalid_header

    LDA.l $306001
    CMP #$4D
    BNE .invalid_header

    LDA.l $306002
    CMP #$37
    BNE .invalid_header

    LDA.l $306003
    CMP #$53
    BNE .invalid_header

    ; Check save format version.
    LDA.l $306004
    CMP #$03
    BNE .invalid_header

    BRA .valid_header

.invalid_header:
    JMP .initialize

.valid_header:
    ; Restore defeated bosses.
    LDA.l !AP_SRAM_BOSS_FLAGS
    STA.l !AP_BOSS_FLAGS

    ; Restore completed Wily stages.
    LDA.l !AP_SRAM_WILY_FLAGS
    STA.l !AP_WILY_FLAGS

    ; Restore Wily Access Codes.
    LDA.l !AP_SRAM_WILY_ACCESS
    STA.l !AP_WILY_ACCESS

    ; Restore vanilla Wily stage-select availability.
    BEQ .no_wily_access

    LDA #$01
    STA.l $7E0B7C

.no_wily_access:
    ; Restore unique item inventory.
    LDA.l !AP_SRAM_UNIQUE_ITEMS
    STA.l $7E0BA4
    ; Restore Robot Master Access Codes.
    LDA.l !AP_SRAM_ROBOT_MASTER_ACCESS
    STA.l !AP_ROBOT_MASTER_ACCESS
    
    ; Restore consumable resources.
    LDA.l !AP_SRAM_LIVES
    STA.l $7E0B81

    LDA.l !AP_SRAM_ETANKS
    STA.l $7E0BA0

    LDA.l !AP_SRAM_WTANKS
    STA.l $7E0BA1

    LDA.l !AP_SRAM_STANKS
    STA.l $7E0BA2

    ; Restore weapon ownership bitmap, receive index and bolts.
    REP #$20

    LDA.l !AP_SRAM_WEAPON_FLAGS
    STA.l !AP_WEAPON_FLAGS

    ; Restore the last received Archipelago item index.
    LDA.l !AP_SRAM_RECV_INDEX
    STA.l !AP_RECV_INDEX_LO

    LDA.l !AP_SRAM_BOLTS
    STA.l $7E0BA6

    SEP #$20

    ; Restore owned weapons with full energy.
    JSL AP_RestoreOwnedWeapons

    ; Restore Beat and remaining whistles.
    LDA.l !AP_SRAM_BEAT
    STA.l $7E0BA3

    ; Restore additional AP location/event state (8 bytes).
    LDA.l !AP_SRAM_RUSH_FLAGS
    STA.l !AP_RUSH_FLAGS

    LDA.l !AP_SRAM_ITEM_FLAGS
    STA.l !AP_ITEM_FLAGS

    LDA.l !AP_SRAM_MEGA_FLAGS
    STA.l !AP_MEGA_FLAGS

    LDA.l !AP_SRAM_MISC_FLAGS
    STA.l !AP_MISC_FLAGS

    LDA.l !AP_SRAM_PROTO_CHECKS
    STA.l !AP_PROTO_CHECKS

    LDA.l !AP_SRAM_PROTO_ITEMS
    STA.l !AP_PROTO_ITEMS

    LDA.l !AP_SRAM_BOSS_RUSH_FLAGS
    STA.l !AP_BOSS_RUSH_FLAGS

    LDA.l !AP_SRAM_GOAL_FLAGS
    STA.l !AP_GOAL_FLAGS

    ; The vanilla game also reads the Proto Man clue bits at $0B78.
    ; Copy only bits 0-1 while preserving unrelated vanilla flags.
    LDA.l !MM7_PROTO_FLAGS
    AND #$FC
    STA.l !MM7_PROTO_FLAGS
    LDA.l !AP_PROTO_ITEMS
    AND #$03
    ORA.l !MM7_PROTO_FLAGS
    STA.l !MM7_PROTO_FLAGS

    ; Restore the 72 Pickupsanity location flags.
    REP #$20

    LDA.l !AP_SRAM_PICKUP_CHECKS
    STA.l !AP_PICKUP_CHECKS

    LDA.l !AP_SRAM_PICKUP_CHECKS+2
    STA.l !AP_PICKUP_CHECKS+2

    LDA.l !AP_SRAM_PICKUP_CHECKS+4
    STA.l !AP_PICKUP_CHECKS+4

    LDA.l !AP_SRAM_PICKUP_CHECKS+6
    STA.l !AP_PICKUP_CHECKS+6

    SEP #$20

    LDA.l !AP_SRAM_PICKUP_CHECKS+8
    STA.l !AP_PICKUP_CHECKS+8

    BRA .done

.initialize:
    ; Invalidate any existing signature.
    LDA #$00
    STA.l $306000

    ; Initialize progress.
    STA.l !AP_SRAM_BOSS_FLAGS
    STA.l !AP_SRAM_WILY_FLAGS
    STA.l !AP_SRAM_WILY_ACCESS
    STA.l !AP_SRAM_ROBOT_MASTER_ACCESS
    STA.l !AP_SRAM_UNIQUE_ITEMS
    ; Initialize weapon ownership.
    STA.l !AP_SRAM_WEAPON_FLAGS
    STA.l !AP_SRAM_WEAPON_FLAGS+1
    ; Initialize Beat.
    STA.l !AP_SRAM_BEAT
    ; Save format version (v3; older saves are reinitialized).
    LDA #$03
    STA.l $306004

    ; Write "M7S" first.
    LDA #$4D
    STA.l $306001

    LDA #$37
    STA.l $306002

    LDA #$53
    STA.l $306003

    ; Persist initialized progress and starting resources.
    JSL AP_SaveProgress

    ; Write the initial "M" last.
    ; This marks initialization as complete.
    LDA #$4D
    STA.l $306000

.done:
    REP #$20

    ; Both initialization and loading are complete.
    LDA #$A55A
    STA.l !AP_SAVE_READY

    PLA
    PLP
    RTL

AP_SaveProgress:
    PHP
    REP #$20
    PHA
    SEP #$20

    ; Save defeated Robot Masters.
    LDA.l !AP_BOSS_FLAGS
    STA.l !AP_SRAM_BOSS_FLAGS

    ; Save completed Wily stages.
    LDA.l !AP_WILY_FLAGS
    STA.l !AP_SRAM_WILY_FLAGS

    ; Save Wily Access Codes.
    LDA.l !AP_WILY_ACCESS
    STA.l !AP_SRAM_WILY_ACCESS

    ; Save Robot Master Access Codes.
    LDA.l !AP_ROBOT_MASTER_ACCESS
    STA.l !AP_SRAM_ROBOT_MASTER_ACCESS

    ; Save unique item inventory.
    LDA.l $7E0BA4
    STA.l !AP_SRAM_UNIQUE_ITEMS

    ; Save Beat ownership and remaining whistles.
    LDA.l $7E0BA3
    STA.l !AP_SRAM_BEAT

    ; Save consumable resources.
    LDA.l $7E0B81
    STA.l !AP_SRAM_LIVES

    LDA.l $7E0BA0
    STA.l !AP_SRAM_ETANKS

    LDA.l $7E0BA1
    STA.l !AP_SRAM_WTANKS

    LDA.l $7E0BA2
    STA.l !AP_SRAM_STANKS

    ; Save additional AP location/event state (8 bytes).
    LDA.l !AP_RUSH_FLAGS
    STA.l !AP_SRAM_RUSH_FLAGS

    LDA.l !AP_ITEM_FLAGS
    STA.l !AP_SRAM_ITEM_FLAGS

    LDA.l !AP_MEGA_FLAGS
    STA.l !AP_SRAM_MEGA_FLAGS

    LDA.l !AP_MISC_FLAGS
    STA.l !AP_SRAM_MISC_FLAGS

    LDA.l !AP_PROTO_CHECKS
    STA.l !AP_SRAM_PROTO_CHECKS

    LDA.l !AP_PROTO_ITEMS
    STA.l !AP_SRAM_PROTO_ITEMS

    LDA.l !AP_BOSS_RUSH_FLAGS
    STA.l !AP_SRAM_BOSS_RUSH_FLAGS

    LDA.l !AP_GOAL_FLAGS
    STA.l !AP_SRAM_GOAL_FLAGS

    ; Save weapon and Rush ownership (16 bits).
    REP #$20
    LDA.l !AP_WEAPON_FLAGS
    STA.l !AP_SRAM_WEAPON_FLAGS

    ; Save received item index (16 bits).
    LDA.l !AP_RECV_INDEX_LO
    STA.l !AP_SRAM_RECV_INDEX

    ; Save 16-bit bolt count.
    LDA.l $7E0BA6
    STA.l !AP_SRAM_BOLTS

    ; Save the 72 Pickupsanity location flags.
    ; A is already 16-bit here.

    LDA.l !AP_PICKUP_CHECKS
    STA.l !AP_SRAM_PICKUP_CHECKS

    LDA.l !AP_PICKUP_CHECKS+2
    STA.l !AP_SRAM_PICKUP_CHECKS+2

    LDA.l !AP_PICKUP_CHECKS+4
    STA.l !AP_SRAM_PICKUP_CHECKS+4

    LDA.l !AP_PICKUP_CHECKS+6
    STA.l !AP_SRAM_PICKUP_CHECKS+6

    SEP #$20

    LDA.l !AP_PICKUP_CHECKS+8
    STA.l !AP_SRAM_PICKUP_CHECKS+8

    ; Restore 16-bit A before pulling the saved accumulator.
    REP #$20

    PLA
    PLP
    RTL

AP_CheckResourcesAndSave:
    PHP
    REP #$20
    PHA

    ; Ignore calls before SRAM initialization.
    LDA.l !AP_SAVE_READY
    CMP #$A55A
    BEQ .ready
    JMP .done

.ready:
    SEP #$20

    ; Save any change to a consumable or AP location/event flag.
    ; Lives
    LDA.l $7E0B81
    CMP.l !AP_SRAM_LIVES
    BEQ +
    JMP .save8
+

    ; E-Tanks
    LDA.l $7E0BA0
    CMP.l !AP_SRAM_ETANKS
    BEQ +
    JMP .save8
+

    ; W-Tanks
    LDA.l $7E0BA1
    CMP.l !AP_SRAM_WTANKS
    BEQ +
    JMP .save8
+

    ; S-Tanks
    LDA.l $7E0BA2
    CMP.l !AP_SRAM_STANKS
    BEQ +
    JMP .save8
+

    ; Rush Flags
    LDA.l !AP_RUSH_FLAGS
    CMP.l !AP_SRAM_RUSH_FLAGS
    BEQ +
    JMP .save8
+

    ; Item Flags
    LDA.l !AP_ITEM_FLAGS
    CMP.l !AP_SRAM_ITEM_FLAGS
    BEQ +
    JMP .save8
+

    ; Mega Flags
    LDA.l !AP_MEGA_FLAGS
    CMP.l !AP_SRAM_MEGA_FLAGS
    BEQ +
    JMP .save8
+

    ; Misc Flags
    LDA.l !AP_MISC_FLAGS
    CMP.l !AP_SRAM_MISC_FLAGS
    BEQ +
    JMP .save8
+

    ; Proto Checks
    LDA.l !AP_PROTO_CHECKS
    CMP.l !AP_SRAM_PROTO_CHECKS
    BEQ +
    JMP .save8
+

    ; Proto Items
    LDA.l !AP_PROTO_ITEMS
    CMP.l !AP_SRAM_PROTO_ITEMS
    BEQ +
    JMP .save8
+

    ; Boss Rush Flags
    LDA.l !AP_BOSS_RUSH_FLAGS
    CMP.l !AP_SRAM_BOSS_RUSH_FLAGS
    BEQ +
    JMP .save8
+

    ; Goal Flags
    LDA.l !AP_GOAL_FLAGS
    CMP.l !AP_SRAM_GOAL_FLAGS
    BEQ +
    JMP .save8
+

    ; Bolts (16-bit)
    REP #$20
    LDA.l $7E0BA6
    CMP.l !AP_SRAM_BOLTS
    BNE .save16

    ; Check whether any Pickupsanity flag changed.
    LDA.l !AP_PICKUP_CHECKS
    CMP.l !AP_SRAM_PICKUP_CHECKS
    BNE .save16

    LDA.l !AP_PICKUP_CHECKS+2
    CMP.l !AP_SRAM_PICKUP_CHECKS+2
    BNE .save16

    LDA.l !AP_PICKUP_CHECKS+4
    CMP.l !AP_SRAM_PICKUP_CHECKS+4
    BNE .save16

    LDA.l !AP_PICKUP_CHECKS+6
    CMP.l !AP_SRAM_PICKUP_CHECKS+6
    BNE .save16

    SEP #$20

    LDA.l !AP_PICKUP_CHECKS+8
    CMP.l !AP_SRAM_PICKUP_CHECKS+8
    BNE .save8

    REP #$20
    BRA .done

.save8:
    REP #$20

.save16:
    ; Only write when a persisted value changed.
    JSL AP_SaveProgress

.done:
    PLA
    PLP
    RTL

AP_CheckItemReceiveAndSave:
    PHP
    REP #$20
    PHA

    ; Do not process AP items before SRAM restoration.
    LDA.l !AP_SAVE_READY
    CMP #$A55A
    BNE .done

    SEP #$20

    LDA.l !AP_EXECUTE_FLAG
    BEQ .done

    JSL AP_CheckItemReceive
    JSL AP_SaveProgress

.done:
    REP #$20
    PLA
    PLP
    RTL

AP_GrantWeaponAndRecordOwnership:
    ; A = AP item ID ($01-$0B).
    ; A and X are 8-bit on entry.

    ; Convert item ID to a zero-based table offset.
    SEC
    SBC #$01
    ASL
    TAX

    ; Record ownership in our 16-bit bitmap.
    REP #$20

    LDA.l AP_WeaponBitMaskTable,x
    ORA.l !AP_WEAPON_FLAGS
    STA.l !AP_WEAPON_FLAGS

    ; Grant the weapon using the existing vanilla address table.
    ; Preserve the direct-page pointer $00/$01.
    LDA $00
    PHA

    LDA.l AP_WeaponAddressTable,x
    STA $00

    SEP #$20

    LDA #$9C
    STA ($00)

    ; Restore the direct-page pointer.
    REP #$20
    PLA
    STA $00

    SEP #$20
    RTL


AP_WeaponBitMaskTable:
    dw $0001  ; Freeze Cracker
    dw $0002  ; Danger Wrap
    dw $0004  ; Thunder Bolt
    dw $0008  ; Junk Shield
    dw $0010  ; Slash Claw
    dw $0020  ; Wild Coil
    dw $0040  ; Noise Crush
    dw $0080  ; Scorch Wheel
    dw $0100  ; Rush Coil
    dw $0200  ; Rush Search
    dw $0400  ; Rush Jet
    dw $0800  ; Proto Shield

AP_RestoreOwnedWeapons:
    PHP
    REP #$30
    PHA
    PHX

    ; 11 entries, 2 bytes each.
    LDX #$0000

.loop:
    ; Check whether this weapon is owned.
    LDA.l AP_WeaponBitMaskTable,x
    AND.l !AP_WEAPON_FLAGS
    BEQ .next

    ; Get the vanilla WRAM address for this weapon.
    LDA.l AP_WeaponAddressTable,x

    ; Preserve table index before using X as address.
    PHX
    TAX

    ; Restore weapon with full energy.
    SEP #$20
    LDA #$9C
    STA.l $7E0000,x
    REP #$20

    ; Restore table index.
    PLX

.next:
    INX
    INX
    CPX #$0018
    BCC .loop

    PLX
    PLA
    PLP
    RTL

AP_BeatWhistleConsumedHook:
    ; Preserve vanilla behavior.
    DEC $0BA3
    INC $0BFB

    ; Save updated whistle count.
    JSL AP_SaveProgress

    RTL

assert pc() <= $E10000