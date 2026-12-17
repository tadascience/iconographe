test_that("credits link the photographer and Unsplash, with the application's name", {
  withr::local_options(iconographe.app_name = "my_blog")
  photo <- photos_from_json(list(fake_photo("a", name = "Ada Lovelace")))

  expect_equal(
    unclass(unsplash_credit(photo)),
    paste0(
      "Photo by [Ada Lovelace](https://unsplash.com/@user_a?utm_source=my_blog&utm_medium=referral)",
      " on [Unsplash](https://unsplash.com/?utm_source=my_blog&utm_medium=referral)",
      ", via [iconographe](https://tada.science/iconographe/)"
    )
  )
  expect_equal(
    unsplash_credit(photo, format = "html"),
    paste0(
      "Photo by <a href=\"https://unsplash.com/@user_a?utm_source=my_blog&amp;utm_medium=referral\">Ada Lovelace</a>",
      " on <a href=\"https://unsplash.com/?utm_source=my_blog&amp;utm_medium=referral\">Unsplash</a>",
      ", via <a href=\"https://tada.science/iconographe/\">iconographe</a>"
    )
  )
  expect_equal(
    unsplash_credit(photo, format = "text"),
    "Photo by Ada Lovelace on Unsplash, via iconographe"
  )
})

test_that("the mention of iconographe can be left out", {
  withr::local_options(iconographe.app_name = "my_blog")
  photo <- photos_from_json(list(fake_photo("a")))
  plain <- "Photo by Photographer a on Unsplash"

  expect_equal(unsplash_credit(photo, "text", mention = FALSE), plain)
  expect_no_match(
    unsplash_markdown(photo, track = FALSE, mention = FALSE),
    "tada.science",
    fixed = TRUE
  )
  withr::local_options(iconographe.mention = FALSE)
  expect_equal(unsplash_credit(photo, "text"), plain)
  expect_no_match(
    unsplash_markdown(photo, track = FALSE),
    "tada.science",
    fixed = TRUE
  )

  expect_error(unsplash_credit(photo, mention = NA), "must be `TRUE` or")
})

test_that("names are escaped", {
  withr::local_options(iconographe.app_name = "my_blog")
  photo <- photos_from_json(list(fake_photo(
    "a",
    name = "[Bob] <b>_x_</b> & co"
  )))

  expect_match(
    unsplash_credit(photo),
    "Photo by [\\[Bob\\] \\<b\\>\\_x\\_\\</b\\> & co](",
    fixed = TRUE
  )
  expect_match(
    unsplash_credit(photo, "html"),
    ">[Bob] &lt;b&gt;_x_&lt;/b&gt; &amp; co</a>",
    fixed = TRUE
  )
})

test_that("the application name comes from the option, then the environment", {
  photo <- photos_from_json(list(fake_photo("a")))

  withr::local_envvar(UNSPLASH_APP_NAME = "from_env")
  withr::local_options(iconographe.app_name = NULL)
  expect_match(unsplash_credit(photo), "utm_source=from_env", fixed = TRUE)

  withr::local_options(iconographe.app_name = "from_option")
  expect_match(unsplash_credit(photo), "utm_source=from_option", fixed = TRUE)
})

test_that("without an application name, links use iconographe and warn once", {
  photo <- photos_from_json(list(fake_photo("a")))
  withr::local_envvar(UNSPLASH_APP_NAME = "")
  withr::local_options(iconographe.app_name = NULL)
  rlang::reset_warning_verbosity("iconographe_app_name")

  expect_snapshot(out <- unsplash_credit(photo))
  expect_match(out, "utm_source=iconographe", fixed = TRUE)
  expect_no_warning(unsplash_credit(photo))
})

test_that("Markdown shows the hotlinked image and its credit, and registers its use", {
  local_key("secret-key-123")
  local_used()
  withr::local_options(iconographe.app_name = "my_blog")
  api <- local_api(fake_response(list(url = "x")))
  photo <- photos_from_json(list(fake_photo("a", name = "Ada Lovelace")))

  out <- unsplash_markdown(photo, width = 800)
  expect_s3_class(out, "iconographe_markdown")
  expect_snapshot(out)
  expect_no_match(unclass(out), "secret-key-123", fixed = TRUE)

  expect_length(api$list, 1)
  expect_equal(
    api$list[[1]]$url,
    "https://api.unsplash.com/photos/a/download?ixid=fakea"
  )
})

test_that("Markdown without tracking makes no request", {
  withr::local_options(iconographe.app_name = "my_blog")
  httr2::local_mocked_responses(function(req) stop("No request expected"))
  photo <- photos_from_json(list(fake_photo("a")))

  out <- unsplash_markdown(photo, track = FALSE, alt = "Two [birds]")
  expect_match(
    out,
    "![Two \\[birds\\]](https://images.unsplash.com/photo-a?ixid=fakea&w=1080)",
    fixed = TRUE
  )
})

test_that("Markdown goes into knitr documents as is", {
  skip_if_not_installed("knitr")
  withr::local_options(iconographe.app_name = "my_blog")
  photo <- photos_from_json(list(fake_photo("a")))
  out <- knitr::knit_print(unsplash_credit(photo))
  expect_s3_class(out, "knit_asis")
})

test_that("no photographs give no credit and no Markdown", {
  photo <- photos_from_json(list())
  expect_length(unsplash_credit(photo), 0)
  expect_length(unsplash_credit(photo, "text"), 0)
  expect_length(unsplash_markdown(photo), 0)
})
