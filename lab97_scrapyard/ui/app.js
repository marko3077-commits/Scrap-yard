
window.addEventListener('message', function(event) {
    const data = event.data;

    if (data.action === 'open') {
        document.getElementById('scrap-panel').style.display = 'block';
    }

    if (data.action === 'close') {
        document.getElementById('scrap-panel').style.display = 'none';
    }
});

document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape') {
        document.getElementById('scrap-panel').style.display = 'none';
    }
});
