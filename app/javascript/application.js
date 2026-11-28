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
  let index = 0;

  const get = (id) => document.getElementById(id);

  const syncPhotosToInput = () => {
    const input = get("post-image-input");
    if(!input) return;

    const transfer = new DataTransfer();
    photos.forEach((photo) => transfer.items.add(photo));
    input.files = transfer.files;
  };

  //指定写真と枚数を表示
  const showPhoto = (number) => {
    if (photos.length === 0) return;

    index = number;
    const image = get("post-photo-current");

    image.src = urls[index];
    image.alt = photos[index].name;
    image.hidden = false;
    get("post-photo-counter").textContent = `${index + 1} / ${photos.length}` ;

    get("post-photo-previous").hidden = index === 0;
    get("post-photo-next").hidden = index === photos.length -1;
  };

  //写真変更あったらプレビューの更新
  document.addEventListener("change", (event) => {
    if(event.target.id !== "post-image-input") return;

    const selectedPhotos = Array.from(event.target.files).filter((file) => file.type.startsWith("image/"));
    selectedPhotos.forEach((file) => {
       photos.push(file);
       urls.push(URL.createObjectURL(file));
    });

    syncPhotosToInput();

    if(photos.length === 0) {
      get("post-photo-current").hidden = true;
      get("post-photo-previous").hidden = true;
      get("post-photo-next").hidden = true;
      get("post-photo-counter").textContent = "";
      return;
    }

    showPhoto(photos.length - 1);
  });

  document.addEventListener("turbo:render", () => {
    if (photos.length === 0 || !get("post-image-input")) return;

    syncPhotosToInput();
    showPhoto(index);
  });

  //ボタンで画像切り替え
  document.addEventListener("click",(event) => {
    if (event.target.closest("#post-photo-previous") && index > 0) {
      showPhoto(index - 1);
    }

    if(event.target.closest("#post-photo-next") && index < photos.length - 1){showPhoto(index + 1); }
  });  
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