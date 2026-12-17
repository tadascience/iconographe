# without an application name, links use iconographe and warn once

    Code
      out <- unsplash_credit(photo)
    Condition
      Warning:
      No Unsplash application name: links to Unsplash use "iconographe".
      i Set `UNSPLASH_APP_NAME` to the name of your Unsplash application, for example in '~/.Renviron'.
      This warning is displayed once per session.

# Markdown shows the hotlinked image and its credit, and registers its use

    Code
      out
    Output
      ![Alternative text of a](https://images.unsplash.com/photo-a?ixid=fakea&w=800)\
      Photo by [Ada Lovelace](https://unsplash.com/@user_a?utm_source=my_blog&utm_medium=referral) on [Unsplash](https://unsplash.com/?utm_source=my_blog&utm_medium=referral), via [iconographe](https://tada.science/iconographe/)
      

