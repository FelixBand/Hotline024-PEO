function onSpawnNote(id, noteData, noteType, isSustainNote)

    if noteType ~= 'Swap Note' or not playsAsBF() then
        return
    end

    local strumTime = getPropertyFromGroup('notes', id, 'strumTime')
    local songPosition = getSongPosition()
    local songSpeed = getProperty('songSpeed')
    local playbackRate = getProperty('playbackRate')

    local extraTime = isSustainNote and 1200 or 1300

    local delay = (
        strumTime - songPosition -
        (extraTime / (songSpeed / playbackRate))
    ) / 1000

    local offsetX = getPropertyFromGroup('notes', id, 'offsetX')
    local mustPress = getPropertyFromGroup('notes', id, 'mustPress')

    local targetGroup = mustPress and 'opponentStrums' or 'playerStrums'
    local otherGroup = mustPress and 'playerStrums' or 'opponentStrums'

    local targetX = getPropertyFromGroup(targetGroup, noteData, 'x')
    local otherX = getPropertyFromGroup(otherGroup, noteData, 'x')

    local swapOffset = targetX - otherX

    setPropertyFromGroup('notes', id, 'offsetX', offsetX + swapOffset)

    local tweenTime = math.min(delay * 0.5, 3) / playbackRate / songSpeed
    local startDelay = delay / playbackRate

    runHaxeCode([[
        var note = game.notes.members[]]..id..[[];
        if (note != null) {
            FlxTween.tween(note, {offsetX: ]]..offsetX..[[}, ]]..tweenTime..[[, {
                ease: FlxEase.quartOut,
                startDelay: ]]..startDelay..[[
            });
        }
    ]])
end