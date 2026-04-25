Rails.application.routes.draw do
  devise_for(:users)

  root({ :to => "venues#index" })

  get("/venues", { :controller => "venues", :action => "index", :as => "venues" })
  get("/venues/new", { :controller => "venues", :action => "new", :as => "new_venue" })
  post("/venues", { :controller => "venues", :action => "create" })
  get("/venues/:id", { :controller => "venues", :action => "show", :as => "venue" })
  get("/venues/:id/edit", { :controller => "venues", :action => "edit", :as => "edit_venue" })
  patch("/venues/:id", { :controller => "venues", :action => "update" })
  delete("/venues/:id", { :controller => "venues", :action => "destroy" })

  post("/venues/:venue_id/reviews", { :controller => "reviews", :action => "create", :as => "venue_reviews" })
  delete("/reviews/:id", { :controller => "reviews", :action => "destroy", :as => "review" })
end
