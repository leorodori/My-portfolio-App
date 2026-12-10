// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import { Application } from "@hotwired/stimulus"
import GoalUnitSelectController from "controllers/goal_unit_select_controller"

const application = Application.start()
application.register("goal-unit-select", GoalUnitSelectController)