let config = {};
let currentMenu = 'main';
let menuHistory = [];
let currentIndex = 0;
let menuOpen = false;

const itemsList = document.getElementById('items-list');
const menuTitle = document.getElementById('menu-title');
const menuPagination = document.getElementById('menu-pagination');
const descriptionText = document.getElementById('description-text');
const descriptionBox = document.getElementById('description-box');

async function post(name, data = {}) {
    try {
        const resourceName = GetParentResourceName();
        await fetch(`https://${resourceName}/${name}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(data)
        });
    } catch (e) {}
}

function playSound(name) {
    post('playSound', { sound: name });
}

function updateConfigWithPlayerData(playerData) {
    if (config['wallet']) {
        config['wallet'].items.forEach(item => {
            if (item.value === 'money') item.rightLabel = `${playerData.money.toLocaleString()}$`;
            if (item.value === 'bank') item.rightLabel = `${playerData.bank.toLocaleString()}$`;
            if (item.value === 'black_money') item.rightLabel = `${playerData.black_money.toLocaleString()}$`;
            if (item.value === 'job') item.rightLabel = `${playerData.job_label} - ${playerData.grade_label}`;
            if (item.value === 'job2') item.rightLabel = `${playerData.job2_label} - ${playerData.grade2_label}`;
        });
    }
}

function buildMenu(menuId, index = 0) {
    const menuData = config[menuId];
    if (!menuData) return;
    currentMenu = menuId;
    currentIndex = index;
    menuTitle.textContent = menuData.title;
    itemsList.innerHTML = '';
    menuData.items.forEach((item, i) => {
        const itemEl = document.createElement('div');
        itemEl.className = 'menu-item';
        if (i === currentIndex) itemEl.classList.add('active');
        let rightContent = '';
        if (item.rightLabel) {
            rightContent = `<span class="right-label">${item.rightLabel}</span>`;
        } else if (item.action === 'submenu') {
            rightContent = `<div class="arrow-box"><i class="fa-solid fa-chevron-right arrow"></i></div>`;
        }
        itemEl.innerHTML = `<span class="item-label">${item.label}</span>${rightContent}`;
        itemsList.appendChild(itemEl);
    });
    updateDescription();
    updatePagination();
}

function updateSelection() {
    const items = itemsList.querySelectorAll('.menu-item');
    items.forEach((item, i) => {
        if (i === currentIndex) item.classList.add('active');
        else item.classList.remove('active');
    });
    updateDescription();
    updatePagination();
}

function updateDescription() {
    const menuData = config[currentMenu];
    const item = menuData.items[currentIndex];
    if (item && item.desc) {
        descriptionBox.style.display = 'block';
        descriptionText.textContent = item.desc;
    } else {
        descriptionBox.style.display = 'none';
    }
}

function updatePagination() {
    const menuData = config[currentMenu];
    menuPagination.textContent = `${currentIndex + 1}/${menuData.items.length}`;
}

window.addEventListener('message', function(event) {
    const data = event.data;
    if (data.action === 'openMenu') {
        config = data.config;
        updateConfigWithPlayerData(data.playerData);
        document.getElementById('menu-container').style.display = 'block';
        menuOpen = true;
        menuHistory = [];
        buildMenu('main');
    } else if (data.action === 'closeMenu') {
        document.getElementById('menu-container').style.display = 'none';
        menuOpen = false;
    } else if (data.action === 'updateSubmenu') {
        config[data.menuId].items = data.items;
        if (currentMenu === data.menuId) buildMenu(data.menuId);
    } else if (data.action === 'setCinemaMode') {
        const bars = document.querySelectorAll('.black-bar');
        bars.forEach(bar => {
            if (data.status) bar.classList.add('active');
            else bar.classList.remove('active');
        });
    } else if (data.action === 'keyUp') {
        if (!menuOpen) return;
        const menuData = config[currentMenu];
        currentIndex = (currentIndex - 1 + menuData.items.length) % menuData.items.length;
        playSound('UPDOWN');
        updateSelection();
    } else if (data.action === 'keyDown') {
        if (!menuOpen) return;
        const menuData = config[currentMenu];
        currentIndex = (currentIndex + 1) % menuData.items.length;
        playSound('UPDOWN');
        updateSelection();
    } else if (data.action === 'keyEnter') {
        if (!menuOpen) return;
        const menuData = config[currentMenu];
        const item = menuData.items[currentIndex];
        if (item.action === 'submenu') {
            playSound('SELECT');
            menuHistory.push({ id: currentMenu, index: currentIndex });
            buildMenu(item.value);
            post('selectItem', { action: 'submenu', value: item.value });
        } else {
            playSound('SELECT');
            post('selectItem', { action: item.action, value: item.value });
        }
    } else if (data.action === 'keyBack') {
        if (!menuOpen) return;
        if (menuHistory.length > 0) {
            playSound('BACK');
            const lastMenu = menuHistory.pop();
            buildMenu(lastMenu.id, lastMenu.index);
        } else {
            playSound('BACK');
            post('closeMenu');
            document.getElementById('menu-container').style.display = 'none';
            menuOpen = false;
        }
    }
});
