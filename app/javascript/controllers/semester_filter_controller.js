import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["select", "row", "count"]

  connect() {
    this.filter()
  }

  filter() {
    const selected = this.selectTarget.value
    let visibleCount = 0

    this.rowTargets.forEach((row) => {
      const matches = !selected || row.dataset.semester === selected
      row.classList.toggle("d-none", !matches)
      if (matches) visibleCount += 1
    })

    if (this.hasCountTarget) {
      const total = this.rowTargets.length
      this.countTarget.textContent = `Showing ${visibleCount} of ${total} courses`
    }
  }
}
