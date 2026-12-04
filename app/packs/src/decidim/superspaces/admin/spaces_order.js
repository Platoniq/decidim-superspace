// Provided by decidim-admin in the app that installs this module
// eslint-disable-next-line import/no-unresolved
import createSortList from "src/decidim/admin/sort_list.component"

// "Order spaces" page: each section is its own sortable list. Decidim's generic
// admin lists use acceptFrom ".js-connect", which in html5sortable also stops
// drops inside the same list, so these lists are set up here with
// acceptFrom: null (items only move within their own list) and save the new
// order as soon as it changes.
const saveOrder = (list) => {
  const tokenTag = document.querySelector("meta[name=csrf-token]")
  let token = ""
  if (tokenTag) {
    token = tokenTag.content
  }
  fetch(list.dataset.sortUrl, {
    method: "PUT",
    headers: {
      "Content-Type": "application/json",
      "X-CSRF-Token": token
    },
    body: JSON.stringify({
      type: list.dataset.spaceType,
      // eslint-disable-next-line camelcase
      ids_order: Array.from(list.querySelectorAll("li[data-link-id]")).map((item) => item.dataset.linkId)
    })
  })
}

const init = () => {
  document.querySelectorAll("ul.js-spaces-order").forEach((list) => {
    if (list.dataset.sortableReady) {
      return
    }
    list.dataset.sortableReady = "true"
    createSortList(list, {
      handle: "li",
      forcePlaceholderSize: true,
      acceptFrom: null,
      onSortUpdate: () => saveOrder(list)
    })
  })
}

document.addEventListener("turbo:load", init)
document.addEventListener("DOMContentLoaded", init)
