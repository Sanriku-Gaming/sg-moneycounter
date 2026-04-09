local Translations = {
  label = {
    counterTarget = 'Money Counter #%s',
  },
  progress = {
    countLabel = 'Counting marked bills...',
    stackLabel = 'Stacking marked bills...',
  },
  menu = {
    mainHeader = 'Counted Bills',
    subHeader = 'Total Bags: %s',
    subText = 'Total Value: $%s<br>Max Bag Size: $%s',
    close = 'Close',
  },
  command = {
    resetText = '(Admin Only) Reset Money Counter Status',
    resetHelpText = 'Money Counter # to reset',
    giveText = '(God Only) Give Marked Bills',
    giveHelpText1 = 'Total Worth',
    giveHelpText2 = 'Max Bag Worth',
    giveHelpText3 = 'Target ID (blank for self)',
  },
  notify = {
    inUse = 'This money counter is being used. Wait your turn!',
    loadingBills = 'Loading %s into Money Counter #%s',
    stackedBills = '%s have been stacked. Grab them from Money Counter #%s',
    takingBills = 'Taking %s from Money Counter #%s',
    counterReset = 'Money Counter #%s has been successfully reset.',
    counterMissing = 'Money Counter #%s does not exist. Check the number and try again',
    stacking = 'Stacking Marked Bills...',
    missingVal = '[ERROR] Missing arguments in command. Argument: %s',
  },
  webhook = {
    main = '- [slot %s] %s x %s ($%s each)',
    countBills = '### [COUNTING BILLS]\n**Player:** %s\n**Money Counter:** %s.\n**Items:**\n%s',
    returnBills = '### [RETURNING BILLS]\n**Player:** %s\n**Money Counter:** %s.\n**Items:**\n%s',
    stackBills = '### [STACKED BILLS]\n**Player:** %s\n**Money Counter:** %s.\n**Results:**\nStacks: %s - Total Worth: $%s',
    resetCommand = '### [RESET COUNTER]\n**Player:** %s\n**Reset Counter:** %s\n**Result:** Success!',
    giveCommand = '### [GIVE BILLS]\n**Player:** %s\n**Target:** %s\n**Amount:**\nStacks: %s - Total Worth: $%s',
  },
  debug = {
    loadModel = '^5Debug^7: ^2Loading Model^7: ^6%s^7',
    modelTO = '^5Debug^7: ^3LoadModel^7: ^1Timed out loading model^7: ^8%s^7',
    propCreated = '^5Debug^7: ^6Prop Created^7: ^8%s^7',
    propCreated2 = 'prop %s, Money Counter #%s Created at %s',
    secret = 'Generated Secret Key: %s',
    dropped = 'Player Dropped [%s]: setting counter [%s] available.',
    notFound = 'Player Not Found for source [%s]',
  },
}

Lang = Locale:new({
  phrases = Translations,
  warnOnMissing = true
})