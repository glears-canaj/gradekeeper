import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "modal",
    "title",
    "subtitle",
    "loading",
    "error",
    "empty",
    "stats",
    "count",
    "min",
    "max",
    "mean",
    "stdDev"
  ]

  async open(event) {
    event.preventDefault()
    const url = event.currentTarget.dataset.url
    if (!url) return

    this.resetState()
    const modal = window.bootstrap.Modal.getOrCreateInstance(this.modalTarget)
    modal.show()

    try {
      const response = await fetch(url, { headers: { Accept: "application/json" } })
      if (!response.ok) {
        throw new Error("Could not load course statistics.")
      }

      const data = await response.json()
      this.titleTarget.textContent = `${data.course_code} — ${data.course_name}`
      this.subtitleTarget.textContent = data.semester
      this.loadingTarget.classList.add("d-none")

      if (data.count === 0) {
        this.emptyTarget.classList.remove("d-none")
      } else {
        this.countTarget.textContent = data.count
        this.minTarget.textContent = data.min
        this.maxTarget.textContent = data.max
        this.meanTarget.textContent = Number(data.mean).toFixed(2)
        this.stdDevTarget.textContent = Number(data.std_dev).toFixed(2)
        this.statsTarget.classList.remove("d-none")
      }
    } catch (_err) {
      this.loadingTarget.classList.add("d-none")
      this.errorTarget.textContent = "Unable to load statistics right now. Please try again."
      this.errorTarget.classList.remove("d-none")
    }
  }

  resetState() {
    this.titleTarget.textContent = "Course Statistics"
    this.subtitleTarget.textContent = ""
    this.loadingTarget.classList.remove("d-none")
    this.errorTarget.classList.add("d-none")
    this.emptyTarget.classList.add("d-none")
    this.statsTarget.classList.add("d-none")
  }
}
