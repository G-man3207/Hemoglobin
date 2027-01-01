hemo.command('shout', 'The words that you selected, louder', ({ selection, args }) => (selection || args.join(' ')).toUpperCase())
