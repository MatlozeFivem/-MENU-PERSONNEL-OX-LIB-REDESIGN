ESX = exports["es_extended"]:getSharedObject()


ESX.RegisterServerCallback('md_menuf5:getPlayerData', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        local data = {
            money = xPlayer.getMoney(),
            bank = xPlayer.getAccount('bank').money,
            black_money = xPlayer.getAccount('black_money').money,
            job_label = xPlayer.job.label,
            grade_label = xPlayer.job.grade_label,
            job_grade_name = xPlayer.job.grade_name,
            job2_label = (xPlayer.job2 and xPlayer.job2.label) or "Aucune",
            grade2_label = (xPlayer.job2 and xPlayer.job2.grade_label) or "Aucun",
            job2_grade_name = (xPlayer.job2 and xPlayer.job2.grade_name) or "none"
        }
        cb(data)
    else
        cb(nil)
    end
end)


ESX.RegisterServerCallback('md_menuf5:getInvoices', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    MySQL.Async.fetchAll('SELECT id, label, amount FROM billing WHERE identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(result)
        cb(result or {})
    end)
end)


RegisterServerEvent('md_menuf5:payInvoice')
AddEventHandler('md_menuf5:payInvoice', function(invoiceId)
    local xPlayer = ESX.GetPlayerFromId(source)
    MySQL.Async.fetchAll('SELECT amount FROM billing WHERE id = @id', {
        ['@id'] = invoiceId
    }, function(result)
        if result[1] then
            local amount = result[1].amount
            if xPlayer.getMoney() >= amount then
                xPlayer.removeMoney(amount)
                MySQL.Async.execute('DELETE FROM billing WHERE id = @id', { ['@id'] = invoiceId })
                TriggerClientEvent('esx:showNotification', xPlayer.source, "Vous avez payé une facture de ~g~" .. amount .. "$")
            elseif xPlayer.getAccount('bank').money >= amount then
                xPlayer.removeAccountMoney('bank', amount)
                MySQL.Async.execute('DELETE FROM billing WHERE id = @id', { ['@id'] = invoiceId })
                TriggerClientEvent('esx:showNotification', xPlayer.source, "Vous avez payé une facture de ~g~" .. amount .. "$ (Banque)")
            else
                TriggerClientEvent('esx:showNotification', xPlayer.source, "~r~Vous n'avez pas assez d'argent")
            end
        end
    end)
end)


RegisterServerEvent('md_menuf5:boss_recruit')
AddEventHandler('md_menuf5:boss_recruit', function(targetId)
    local xPlayer = ESX.GetPlayerFromId(source)
    local xTarget = ESX.GetPlayerFromId(targetId)

    if xPlayer.job.grade_name == 'boss' then
        xTarget.setJob(xPlayer.job.name, 0)
        TriggerClientEvent('esx:showNotification', xPlayer.source, "Vous avez recruté ~b~" .. xTarget.name)
        TriggerClientEvent('esx:showNotification', targetId, "Vous avez été recruté par ~b~" .. xPlayer.job.label)
    elseif xPlayer.job2 and xPlayer.job2.grade_name == 'boss' then
        xTarget.setJob2(xPlayer.job2.name, 0)
        TriggerClientEvent('esx:showNotification', xPlayer.source, "Vous avez recruté ~b~" .. xTarget.name .. " ~s~dans l'organisation")
        TriggerClientEvent('esx:showNotification', targetId, "Vous avez été recruté dans l'organisation ~b~" .. xPlayer.job2.label)
    end
end)
