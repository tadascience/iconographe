test_that("the page shows hotlinked, credited and escaped photographs", {
  withr::local_options(iconographe.app_name = "my_blog")
  photo <- photos_from_json(list(
    fake_photo("a", name = "Ada <script>", alt_description = "A \"bird\""),
    fake_photo("b")
  ))
  path <- unsplash_view(photo)
  page <- paste(readLines(path, encoding = "UTF-8"), collapse = "\n")

  expect_match(path, "\\.html$")
  expect_match(page, "photo-a?ixid=fakea&amp;w=1080", fixed = TRUE)
  expect_match(page, "photo-b?ixid=fakeb&amp;w=1080", fixed = TRUE)
  expect_match(page, "alt=\"A &quot;bird&quot;\"", fixed = TRUE)
  expect_match(page, "Ada &lt;script&gt;</a> on", fixed = TRUE)
  expect_match(page, "utm_source=my_blog&amp;utm_medium=referral", fixed = TRUE)
  expect_no_match(page, "<script>", fixed = TRUE)
  expect_match(page, "<span class=\"id\">photo id: a</span>", fixed = TRUE)
  expect_match(page, "<span class=\"id\">photo id: b</span>", fixed = TRUE)

  path <- unsplash_view(photo[1], width = 400)
  page <- paste(readLines(path), collapse = "\n")
  expect_match(page, "photo-a?ixid=fakea&amp;w=400", fixed = TRUE)
})

test_that("previewing makes no request and registers nothing", {
  withr::local_options(iconographe.app_name = "my_blog")
  local_used()
  api <- local_api()
  unsplash_view(photos_from_json(list(fake_photo("a"))))

  expect_length(api$list, 0)
  expect_equal(the$used, character())
})

test_that("ids seen in a search need no request, others need one", {
  withr::local_options(iconographe.app_name = "my_blog")
  local_key()
  local_seen()
  api <- local_api(
    fake_response(fake_search_page(c("a", "b"))),
    fake_response(fake_photo("c"))
  )
  unsplash_search("conflict bird")
  unsplash_view("b")
  expect_length(api$list, 1)

  unsplash_view(c("a", "c"))
  unsplash_view("c")
  expect_length(api$list, 2)
  expect_equal(api$list[[2]]$url, "https://api.unsplash.com/photos/c")
})

test_that("the page opens in the viewer, only in interactive sessions", {
  withr::local_options(iconographe.app_name = "my_blog")
  opened <- character()
  withr::local_options(viewer = function(url) opened <<- c(opened, url))
  photo <- photos_from_json(list(fake_photo("a")))

  rlang::with_interactive(unsplash_view(photo), value = FALSE)
  expect_length(opened, 0)
  path <- rlang::with_interactive(unsplash_view(photo), value = TRUE)
  expect_equal(opened, path)
})

test_that("only photographs and valid ids can be viewed", {
  api <- local_api()
  expect_snapshot(error = TRUE, {
    unsplash_view(1)
    unsplash_view("../me")
    unsplash_view(NA_character_)
    unsplash_view(character())
  })
  expect_length(api$list, 0)
})

test_that("printed photographs link to what the console supports", {
  local_seen()
  withr::local_options(iconographe.app_name = "my_blog")
  photo <- photos_from_json(list(fake_photo("a")))

  withr::with_options(
    list(cli.hyperlink = FALSE),
    expect_equal(photo_links(photo), "a")
  )
  local({
    local_links(run = FALSE)
    link <- photo_links(photo)
    expect_equal(cli::ansi_strip(link), "a")
    expect_match(
      link,
      "https://unsplash.com/photos/a?utm_source=my_blog&utm_medium=referral",
      fixed = TRUE
    )
  })
  local({
    local_links(run = TRUE)
    link <- photo_links(photo)
    expect_equal(cli::ansi_strip(link), "a")
    expect_match(
      link,
      "x-r-run:iconographe::unsplash_view(\"a\")",
      fixed = TRUE
    )
    # A click needs no request.
    expect_equal(as.character(photos_by_id("a")), "a")
  })
})

test_that("links never carry an unexpected id or page", {
  local_seen()
  photo <- photos_from_json(list(
    fake_photo("a\"); stop(\"b", links = list(html = "https://example.com"))
  ))
  local_links(run = TRUE)
  expect_equal(photo_links(photo), format(photo))
  local_links(run = FALSE)
  expect_equal(photo_links(photo), format(photo))
})

test_that("links keep the columns aligned, and printing does not warn", {
  local_seen()
  local_links(run = FALSE)
  withr::local_options(iconographe.app_name = NULL)
  withr::local_envvar(UNSPLASH_APP_NAME = NA)
  photos <- photos_tibble(photos_from_json(lapply(c("a", "bbbb"), fake_photo)))

  expect_no_warning(lines <- format(photos, width = 100))
  expect_snapshot(writeLines(cli::ansi_strip(lines)))
})
