output "app_states" {
  description = "State of every app managed here."
  value = merge(
    { (truenas_app.core.name) = truenas_app.core.state },
    { for app in truenas_app.services : app.name => app.state },
  )
}
