"""Split the exported Godot pack for the size-limited GitHub upload channel."""
from pathlib import Path
import hashlib
import sys

def prepare(folder: Path):
    web = folder / 'web'
    pages = folder / 'pages'
    pages.mkdir(exist_ok=True)
    pack = (web / 'index.pck').read_bytes()
    digest = hashlib.sha256(pack).hexdigest()
    size = 1_500_000
    parts = range(0, len(pack), size)
    for index, start in enumerate(parts):
        (pages / f'data-{index:02}').write_bytes(pack[start:start + size])
    html = (web / 'index.html').read_text()
    start = html.index('engine.startGame({')
    end = html.index('}).then(() => {', start) + 2
    loader = """
        async function loadPack() {
            const pack = new Uint8Array(PACK_SIZE);
            let received = 0;
            statusProgress.max = pack.length;
            await Promise.all(Array.from({length: PART_COUNT}, async (_, i) => {
                const response = await fetch('data-' + String(i).padStart(2,'0') + '?v=DIGEST');
                if (!response.ok) throw new Error('Falha ao baixar o jogo: ' + response.status);
                const bytes = new Uint8Array(await response.arrayBuffer());
                if (bytes.length !== Math.min(PART_SIZE, pack.length - i * PART_SIZE)) throw new Error('Download incompleto');
                pack.set(bytes, i * PART_SIZE);
                received += bytes.length;
                statusProgress.value = received;
            }));
            const hash = await crypto.subtle.digest('SHA-256', pack);
            const hex = Array.from(new Uint8Array(hash), n => n.toString(16).padStart(2, '0')).join('');
            if (hex !== 'DIGEST') throw new Error('Arquivo incompleto. Recarregue a página.');
            return engine.preloadFile(pack, 'index.pck');
        }
        Promise.all([engine.init('index'), loadPack()]).then(() => engine.start({args: ['--main-pack', 'index.pck']}))"""
    loader = loader.replace('PACK_SIZE', str(len(pack))).replace('PART_SIZE', str(size))
    loader = loader.replace('PART_COUNT', str(len(parts))).replace('DIGEST', digest)
    (pages / 'index.html').write_text(html[:start] + loader + html[end:])

if __name__ == '__main__':
    prepare(Path(sys.argv[1]))
