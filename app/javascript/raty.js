import Raty from "raty-js";

/*投稿フォーム　星評価*/
const initializeRatings = (selector, scoreName) => {
  const elem = document.querySelector(selector);
  if (!elem) return;

  elem.innerHTML = "";

  new Raty(elem, {
    starOn: elem.dataset.starOn,
    starOff: elem.dataset.starOff,
    scoreName: scoreName,
    score: elem.dataset.score ? Number(elem.dataset.score) : undefined,
    number: 5
  }).init();
};

const initializePostRatings = () => {
  initializeRatings("#taste_rating", "post[taste_rating]");
  initializeRatings("#price_rating", "post[price_rating]");
  initializeRatings("#repeat_rating", "post[repeat_rating]");
  initializeRatings("#overall_rating", "post[overall_rating]");
}

document.addEventListener("turbo:load", initializePostRatings);
document.addEventListener("turbo:render", initializePostRatings);


/*投稿詳細画面　星評価（編集不可）*/
document.addEventListener("turbo:load", () => {
  const ratings = document.querySelectorAll(".post-show-rating");

  ratings.forEach((elem) => {
    elem.innerHTML = "";

    new Raty(elem, {
      readOnly: true,
      score: Number(elem.dataset.score),
      starOn: elem.dataset.starOn,
      starOff: elem.dataset.starOff,
      number: 5
    }).init();
  });
});

