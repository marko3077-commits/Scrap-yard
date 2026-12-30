

RegisterNetEvent('lab97_scrapyard:server:tiktokGift', function(donorName, giftType)
    local src = source

    -- Ovaj dogadjaj je samo priprema.
    -- Stvarni TikTok konektor mora da bude
    -- poseban, autorizovan izvor dogadjaja.

    if not IsPlayerAceAllowed(src, 'scrapyard.tiktok') then
        print('[SCRAP YARD] Neovlascen TikTok zahtev.')
        return
    end

    if type(donorName) ~= 'string' or type(giftType) ~= 'string' then
        return
    end

    print(('[SCRAP YARD] TikTok poklon od %s: %s'):format(
        donorName,
        giftType
    ))
end)


