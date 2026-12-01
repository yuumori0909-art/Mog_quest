// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"
import "raty"

/*新規登録　ユーザー画像切り替え*/
document.addEventListener("change", (event) => {
  if(event.target.id !== "profile-image-input") return;

  const file = event.target.files[0];
  if (!file) return;
  
  document.getElementById("profile-image-preview").src =
  URL.createObjectURL(file);
});


/*画像投稿　表示方法*/
(() => {
  let photos = [];
  let urls = [];

  const get = (id) => document.getElementById(id);

  const syncPhotosToInput = () => {
    const input = get("post-image-input");
    if(!input) return;

    const transfer = new DataTransfer();
    photos.forEach((photo) => transfer.items.add(photo));
    input.files = transfer.files;
  };

  const renderPhotoPreviews = () => {
    const container = get("post-photo-list");
    if (!container) return;

    container.querySelectorAll(".post-new-photo-preview").forEach((item) => item.remove());

    photos.forEach((photo, photoIndex) => {
      const wrapper = document.createElement("div");
      wrapper.className = "post-edit-photo-item post-new-photo-preview";

      const image = document.createElement("img");
      image.src = urls[photoIndex];
      image.alt = photo.name;
      image.className = "post-edit-photo";

      const button = document.createElement("button");
      button.type = "button";
      button.className = "post-new-photo-remove";
      button.dataset.index = photoIndex;
      button.textContent = "削除";

      wrapper.append(image);
      wrapper.append(button);
      container.append(wrapper);
    });
  };
  //ファイル選択時プレビューの更新
  document.addEventListener("change", (event) => {
    if(event.target.id !== "post-image-input") return;

    const selectedPhotos = Array.from(event.target.files).filter((file) => file.type.startsWith("image/"));
    selectedPhotos.forEach((file) => {
       photos.push(file);
       urls.push(URL.createObjectURL(file));
    });

    syncPhotosToInput();

    renderPhotoPreviews();
  });

  document.addEventListener("turbo:render", () => {
    if (!get("post-image-input")) return;

    syncPhotosToInput();
    renderPhotoPreviews();
  });
  //投稿成功後画像を空にする
  document.addEventListener("turbo:submit-end", (event) => {
    const { success, formSubmission } = event.detail;
    const form = formSubmission.formElement;
    const input = form.querySelector("#post-image-input");

    if (!success || !input) return;

    urls.forEach((url) => URL.revokeObjectURL(url));
    photos = [];
    urls = [];
    input.value = "";

    form.querySelectorAll(".post-new-photo-preview").forEach((item) => item.remove());
  });

  document.addEventListener("click", (event) => {
    const button = event.target.closest(".post-new-photo-remove");
    if (!button) return;

    const photoIndex = Number(button.dataset.index);

    URL.revokeObjectURL(urls[photoIndex]);
    photos.splice(photoIndex,1);
    urls.splice(photoIndex,1);

    syncPhotosToInput();
    renderPhotoPreviews();
  })
})();



/*【共通】投稿画像表示*/
document.addEventListener("turbo:load", () => {
  //スライドショー取得
  const slideshows = document.querySelectorAll(".post-photo-slideshow");

  slideshows.forEach((slideshow) => {
    const photos = slideshow.querySelectorAll(".post-photo");

    const previousButton = slideshow.querySelector(".post-photo-previous");
    const nextButton = slideshow.querySelector(".post-photo-next");
    const counter = slideshow.querySelector(".post-photo-counter");

    if(photos.length === 0 || !previousButton || !nextButton || !counter) return;

    let currentIndex = 0;
    //写真表示（ボタン・枚数表示の更新）
    const showPhoto = (index) => {
      photos.forEach((photo, photoIndex) => {
        photo.hidden = photoIndex !== index;
      });

      currentIndex = index;

      previousButton.hidden = index === 0;
      nextButton.hidden = index === photos.length - 1;
      counter.textContent = `${index + 1} / ${photos.length}`;
    };

    showPhoto(0);
    //ボタン切り替え
    previousButton.addEventListener("click",() => {
      if (currentIndex > 0) {
        showPhoto(currentIndex - 1);
      }
    });  

    nextButton.addEventListener("click",() => {
      if (currentIndex < photos.length - 1) {
        showPhoto(currentIndex + 1);
      }
    });  
  });
});  


/*タグ　追加*/
document.addEventListener("click", (event) => {
  if (event.target.id !== "button-tag") return;

  const tagName = document.getElementById("new-tag-name").value.trim();

  if(tagName.length === 0) return;

  const alreadyAdded = Array.from(document.querySelectorAll("#hidden-tag input")).some((field) => field.value === tagName);

  if (alreadyAdded){
    document.getElementById("new-tag-name").value = "";
    return;
  }

  const chip = document.createElement("span");
  chip.classList.add("post-tag");
  chip.textContent = tagName;
  document.getElementById("add-tag").append(chip);

  //Railsに送る隠し入力欄
  const hiddenField = document.createElement("input");
  hiddenField.type = "hidden";
  hiddenField.name = "post[tag_names][]";
  hiddenField.value = tagName;
  document.getElementById("hidden-tag").append(hiddenField);

  document.getElementById("new-tag-name").value = "";

});