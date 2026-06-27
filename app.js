const DB_NAME = "moments-local-db";
const DB_VERSION = 1;
const POSTS_STORE = "posts";
const PROFILE_STORE = "profile";

const state = {
  posts: [],
  profile: {
    name: "Lexie",
    avatar: ""
  },
  draftImages: []
};

const $ = (selector, root = document) => root.querySelector(selector);
const $$ = (selector, root = document) => Array.from(root.querySelectorAll(selector));

const els = {
  screens: $$(".screen"),
  tabs: $$(".tab"),
  openComposer: $("#openComposer"),
  composer: $("#composer"),
  closeComposer: $("#closeComposer"),
  postText: $("#postText"),
  publishButton: $("#publishButton"),
  imageInput: $("#imageInput"),
  pickImages: $("#pickImages"),
  previewGrid: $("#previewGrid"),
  albumStrip: $("#albumStrip"),
  postsList: $("#postsList"),
  todayLabel: $("#todayLabel"),
  statusTime: $("#statusTime"),
  profileStatusTime: $("#profileStatusTime"),
  avatarButton: $("#avatarButton"),
  avatarInput: $("#avatarInput"),
  avatarImage: $("#avatarImage"),
  avatarInitial: $("#avatarInitial"),
  editName: $("#editName")
};

let dbPromise;

function openDb() {
  if (dbPromise) return dbPromise;

  dbPromise = new Promise((resolve, reject) => {
    const request = indexedDB.open(DB_NAME, DB_VERSION);

    request.onupgradeneeded = () => {
      const db = request.result;
      if (!db.objectStoreNames.contains(POSTS_STORE)) {
        db.createObjectStore(POSTS_STORE, { keyPath: "id" });
      }
      if (!db.objectStoreNames.contains(PROFILE_STORE)) {
        db.createObjectStore(PROFILE_STORE, { keyPath: "key" });
      }
    };

    request.onsuccess = () => resolve(request.result);
    request.onerror = () => reject(request.error);
  });

  return dbPromise;
}

async function withStore(name, mode, action) {
  const db = await openDb();

  return new Promise((resolve, reject) => {
    const tx = db.transaction(name, mode);
    const store = tx.objectStore(name);
    const result = action(store);

    if (result instanceof IDBRequest) {
      result.onsuccess = () => resolve(result.result);
      result.onerror = () => reject(result.error);
    } else {
      tx.oncomplete = () => resolve(result);
    }
    tx.onerror = () => reject(tx.error);
  });
}

async function loadPosts() {
  state.posts = await withStore(POSTS_STORE, "readonly", (store) => store.getAll());
  state.posts.sort((a, b) => b.createdAt - a.createdAt);
}

async function loadProfile() {
  const saved = await withStore(PROFILE_STORE, "readonly", (store) => store.get("me"));
  if (saved?.value) state.profile = { ...state.profile, ...saved.value };
}

async function savePost(post) {
  await withStore(POSTS_STORE, "readwrite", (store) => store.put(post));
}

async function removePost(id) {
  await withStore(POSTS_STORE, "readwrite", (store) => store.delete(id));
  state.posts = state.posts.filter((post) => post.id !== id);
  renderProfile();
}

async function saveProfile() {
  await withStore(PROFILE_STORE, "readwrite", (store) =>
    store.put({ key: "me", value: state.profile })
  );
}

function setScreen(screenName) {
  els.screens.forEach((screen) => {
    screen.classList.toggle("is-active", screen.dataset.screen === screenName);
  });
  els.tabs.forEach((tab) => {
    tab.classList.toggle("is-active", tab.dataset.tab === screenName);
  });
}

function openComposer() {
  els.composer.classList.add("is-open");
  els.composer.setAttribute("aria-hidden", "false");
  requestAnimationFrame(() => els.postText.focus());
}

function closeComposer() {
  els.composer.classList.remove("is-open");
  els.composer.setAttribute("aria-hidden", "true");
  clearDraft();
}

function clearDraft() {
  els.postText.value = "";
  state.draftImages = [];
  els.imageInput.value = "";
  renderPreview();
  updatePublishState();
}

function updatePublishState() {
  const hasText = els.postText.value.trim().length > 0;
  const hasImages = state.draftImages.length > 0;
  els.publishButton.disabled = !hasText && !hasImages;
}

async function publishPost() {
  const text = els.postText.value.trim();
  if (!text && state.draftImages.length === 0) return;

  const post = {
    id: crypto.randomUUID(),
    text,
    images: [...state.draftImages],
    createdAt: Date.now()
  };

  await savePost(post);
  state.posts.unshift(post);
  closeComposer();
  setScreen("profile");
  renderProfile();
}

function renderPreview() {
  els.previewGrid.innerHTML = "";

  state.draftImages.forEach((src, index) => {
    const item = document.createElement("div");
    item.className = "preview-item";
    item.innerHTML = `<img alt="" src="${src}" /><button class="remove-preview" type="button" aria-label="移除图片">×</button>`;
    $(".remove-preview", item).addEventListener("click", () => {
      state.draftImages.splice(index, 1);
      renderPreview();
      updatePublishState();
    });
    els.previewGrid.append(item);
  });
}

async function addImages(files) {
  const images = await Promise.all(
    files
      .filter((file) => file.type.startsWith("image/"))
      .slice(0, 9 - state.draftImages.length)
      .map(fileToDataUrl)
  );
  state.draftImages.push(...images);
  renderPreview();
  updatePublishState();
}

function fileToDataUrl(file) {
  return new Promise((resolve, reject) => {
    const reader = new FileReader();
    reader.onload = () => resolve(reader.result);
    reader.onerror = () => reject(reader.error);
    reader.readAsDataURL(file);
  });
}

function renderProfile() {
  renderProfileHeader();
  renderAlbum();
  renderPosts();
}

function renderProfileHeader() {
  els.editName.textContent = state.profile.name || "Lexie";
  els.avatarInitial.textContent = (state.profile.name || "L").trim().charAt(0).toUpperCase();

  if (state.profile.avatar) {
    els.avatarImage.src = state.profile.avatar;
    els.avatarButton.classList.add("has-image");
  } else {
    els.avatarImage.removeAttribute("src");
    els.avatarButton.classList.remove("has-image");
  }
}

function renderAlbum() {
  const images = state.posts.flatMap((post) => post.images);
  els.albumStrip.innerHTML = "";

  if (images.length === 0) {
    const empty = document.createElement("div");
    empty.className = "album-empty";
    empty.textContent = "上传过的图片会出现在这里";
    els.albumStrip.append(empty);
    return;
  }

  images.slice(0, 4).forEach((src, index) => {
    const tile = document.createElement("div");
    tile.className = "album-tile";
    tile.innerHTML = `<img alt="" src="${src}" />`;

    if (index === 3 && images.length > 4) {
      const more = document.createElement("span");
      more.className = "album-more";
      more.textContent = `+${images.length - 3}`;
      tile.append(more);
    }

    els.albumStrip.append(tile);
  });
}

function renderPosts() {
  els.postsList.innerHTML = "";

  if (state.posts.length === 0) {
    const empty = document.createElement("div");
    empty.className = "post-card empty-posts";
    empty.textContent = "还没有发布内容";
    els.postsList.append(empty);
    return;
  }

  const template = $("#postTemplate");
  state.posts.forEach((post) => {
    const node = template.content.firstElementChild.cloneNode(true);
    $("time", node).textContent = formatDateTime(post.createdAt);

    const text = $(".post-text", node);
    text.textContent = post.text;

    const imageWrap = $(".post-images", node);
    if (post.images.length > 1) imageWrap.classList.add("image-grid");
    post.images.forEach((src) => {
      const img = document.createElement("img");
      img.src = src;
      img.alt = "";
      imageWrap.append(img);
    });

    $(".more-button", node).addEventListener("click", async () => {
      const confirmed = confirm("删除这条发布？");
      if (confirmed) await removePost(post.id);
    });

    els.postsList.append(node);
  });
}

function formatDateTime(value) {
  const date = new Date(value);
  const pad = (num) => String(num).padStart(2, "0");
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())} ${pad(date.getHours())}:${pad(date.getMinutes())}`;
}

function setDateLabels() {
  const now = new Date();
  const weekdays = ["星期日", "星期一", "星期二", "星期三", "星期四", "星期五", "星期六"];
  const pad = (num) => String(num).padStart(2, "0");
  els.todayLabel.textContent = `${pad(now.getMonth() + 1)}月${pad(now.getDate())}日 ${weekdays[now.getDay()]}`;
  const time = `${pad(now.getHours())}:${pad(now.getMinutes())}`;
  els.statusTime.textContent = time;
  els.profileStatusTime.textContent = time;
}

async function updateAvatar(files) {
  const [file] = files;
  if (!file || !file.type.startsWith("image/")) return;
  state.profile.avatar = await fileToDataUrl(file);
  await saveProfile();
  renderProfileHeader();
}

async function updateName() {
  const next = prompt("输入昵称", state.profile.name || "Lexie");
  if (next === null) return;
  const name = next.trim();
  if (!name) return;
  state.profile.name = name.slice(0, 20);
  await saveProfile();
  renderProfileHeader();
}

function bindEvents() {
  els.tabs.forEach((tab) => tab.addEventListener("click", () => setScreen(tab.dataset.tab)));
  els.openComposer.addEventListener("click", openComposer);
  els.closeComposer.addEventListener("click", closeComposer);
  els.postText.addEventListener("input", updatePublishState);
  els.publishButton.addEventListener("click", publishPost);
  els.pickImages.addEventListener("click", () => els.imageInput.click());
  els.imageInput.addEventListener("change", () => addImages([...els.imageInput.files]));
  els.avatarButton.addEventListener("click", () => els.avatarInput.click());
  els.avatarInput.addEventListener("change", () => updateAvatar([...els.avatarInput.files]));
  els.editName.addEventListener("click", updateName);
}

async function init() {
  setDateLabels();
  bindEvents();
  await Promise.all([loadPosts(), loadProfile()]);
  renderProfile();

  if ("serviceWorker" in navigator) {
    navigator.serviceWorker.register("./sw.js").catch(() => {});
  }
}

init().catch((error) => {
  console.error(error);
  alert("本地数据加载失败，请刷新后再试。");
});
