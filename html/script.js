// Fix silenzioso per i warning ResizeObserver
window.addEventListener("error", (e) => {
    if (e.message && e.message.includes("ResizeObserver")) {
        e.stopImmediatePropagation();
    }
});

// Debug overlay
function debug(msg) {
    console.log("[HACKERVID] " + msg);
}

let serverToken = null;

// Genera codice random per i pannelli laterali
function generateCode() {
    const lines = [];
    for (let i = 0; i < 80; i++) {
        let line = "";
        for (let j = 0; j < 32; j++) {
            line += Math.random() > 0.5 ? "1" : "0";
        }
        lines.push(`<div class="code-line">${line}</div>`);
    }
    return lines.join("");
}

window.addEventListener('load', () => {
    const left = document.getElementById("code-left");
    const right = document.getElementById("code-right");
    if (left && right) {
        left.innerHTML = generateCode();
        right.innerHTML = generateCode();
    }
});

window.addEventListener('message', function(e) {
    const data = e.data;
    if (!data) return;

    if (data.action === 'playVideo') {

        //debug("Ricevuto playVideo");

        // --- TOKENS CHECK ---
        if (!data.token) {
            //debug("Token mancante");
            return;
        }

        if (!serverToken) serverToken = data.token;

        if (serverToken !== data.token) {
            //debug("Token errato, stop");
            return;
        }

        //debug("Token valido, apro UI");

        // Mostra UI
        document.body.style.display = "block";

        const player = document.getElementById('videoPlayer');

        // Reset iframe prima di caricare un nuovo video
        player.src = "about:blank";

        // Funzione per convertire link YouTube → embed

       function yt(url) {
            let id = null;

            // Match standard YouTube
            const match1 = url.match(/v=([a-zA-Z0-9_-]{11})/);
            if (match1) id = match1[1];

            // Match youtu.be
            const match2 = url.match(/youtu\.be\/([a-zA-Z0-9_-]{11})/);
            if (!id && match2) id = match2[1];

            // Match shorts
            const match3 = url.match(/shorts\/([a-zA-Z0-9_-]{11})/);
            if (!id && match3) id = match3[1];

            // Match /embed/
            const match4 = url.match(/embed\/([a-zA-Z0-9_-]{11})/);
            if (!id && match4) id = match4[1];

            // Se non si trova un ID video → errore
            if (!id) return null;

            return `https://www.youtube.com/embed/${id}?autoplay=1&controls=1`;
        }


        //player.src = yt(data.video);
        const embed = yt(data.video);
        if (!embed) {
            console.log("URL non valido o non convertibile.");
            return;
        }
        player.src = embed;

       // debug("Caricato URL embed: " + player.src);

        const glitch = document.getElementById("glitch");
        if (glitch) {
            glitch.innerText = "VIDEO STREAM ACTIVE...";
        }
    }
});

// CHIUSURA UI
document.getElementById('close').addEventListener('click', function() {
    const player = document.getElementById('videoPlayer');

    // STOP COMPLETO DEL VIDEO YOUTUBE
    player.src = "about:blank";
    player.removeAttribute('src');

    // Nascondi UI
    document.body.style.display = "none";

    fetch(`https://${GetParentResourceName()}/close`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8'
        },
        body: JSON.stringify({})
    }).then(res => res.json()).then(data => {
        //console.log("NUI close OK:", data);
    }).catch(err => {
        //console.error("NUI Close error:", err);
    });
});

