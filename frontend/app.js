// Загружает список записей из API и выводит его на страницу
async function loadItems() {
  const status = document.getElementById('status');
  const list = document.getElementById('items');
  status.textContent = 'Загрузка…';
  list.innerHTML = '';
  try {
    const resp = await fetch('/api/items');
    if (!resp.ok) throw new Error('HTTP ' + resp.status);
    const items = await resp.json();
    for (const it of items) {
      const li = document.createElement('li');
      li.textContent = `#${it.id} — ${it.name}`;
      list.appendChild(li);
    }
    status.textContent = `Записей в базе: ${items.length}`;
  } catch (e) {
    status.textContent = 'Ошибка загрузки: ' + e.message;
  }
}

document.getElementById('reload').addEventListener('click', loadItems);
loadItems();
