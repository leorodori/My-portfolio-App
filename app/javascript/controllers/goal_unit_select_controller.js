import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["categorySelect", "unitSelect"]
  static values = {
    unitsByCategory: Object,
    selectedUnitId: String
  }

  connect() {
    this.syncUnits(this.selectedUnitIdValue)
  }

  changeCategory() {
    this.syncUnits("")
  }

  syncUnits(preferredUnitId = "") {
    if (!this.hasCategorySelectTarget || !this.hasUnitSelectTarget) return

    const categoryId = this.categorySelectTarget.value
    const units = this.unitsByCategoryValue[categoryId] || []
    const currentUnitId = preferredUnitId || this.unitSelectTarget.value

    this.unitSelectTarget.innerHTML = ""

    const promptOption = document.createElement("option")
    promptOption.value = ""
    promptOption.textContent = units.length > 0 ? "単位を選択してください" : "選択可能な単位がありません"
    this.unitSelectTarget.appendChild(promptOption)

    units.forEach((unit) => {
      const option = document.createElement("option")
      option.value = String(unit.id)
      option.textContent = unit.name
      if (String(unit.id) === String(currentUnitId)) {
        option.selected = true
      }
      this.unitSelectTarget.appendChild(option)
    })

    this.unitSelectTarget.disabled = !categoryId || units.length === 0
  }
}