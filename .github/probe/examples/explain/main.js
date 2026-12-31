// Many programs that run a language model answer at an address like this one. If yours has another port, write it here and in `talks_to`. Some want a `model` as well.
const SERVER = 'http://localhost:8080/v1/chat/completions'

hemo.command('explain', 'Explains the words that you selected', async ({ selection }) => {
    if (!selection) return 'Select some words first'
    const content = `Explain this in two or three plain sentences, in the language "${navigator.language}":\n\n${selection}`
    const answer = await fetch(SERVER, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ messages: [{ role: 'user', content }] }) })
    if (!answer.ok) throw new Error(`The language model answered ${answer.status}`)
    return (await answer.json()).choices[0].message.content
})
