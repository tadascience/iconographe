test_that("photographs are parsed from the API's objects", {
  photo <- photos_from_json(list(fake_photo("a"), fake_photo("b")))

  expect_s3_class(photo, "unsplash_photo")
  expect_true(is_unsplash_photo(photo))
  expect_length(photo, 2)
  expect_equal(as.character(photo), c("a", "b"))
  expect_equal(
    vctrs::field(photo, "photographer"),
    c("Photographer a", "Photographer b")
  )
  expect_equal(
    vctrs::field(photo, "profile_url")[1],
    "https://unsplash.com/@user_a"
  )
  expect_equal(
    vctrs::field(photo, "download_location")[1],
    "https://api.unsplash.com/photos/a/download?ixid=fakea"
  )
  expect_equal(
    vctrs::field(photo, "created_at")[1],
    as.POSIXct("2024-05-03 15:00:28", tz = "UTC")
  )
})

test_that("times are parsed in UTC, with an offset or Z, as the API writes them", {
  expect_equal(
    parse_time(c("2017-03-08T11:44:19Z", "2016-05-03T11:00:28-04:00", NA)),
    as.POSIXct(c("2017-03-08 11:44:19", "2016-05-03 15:00:28", NA), tz = "UTC")
  )
})

test_that("missing fields become NA", {
  incomplete <- fake_photo("a")
  incomplete$description <- NULL
  incomplete$user <- NULL
  photo <- photos_from_json(list(incomplete))

  expect_equal(vctrs::field(photo, "description"), NA_character_)
  expect_equal(vctrs::field(photo, "photographer"), NA_character_)
})

test_that("photographs behave as vectors", {
  photo <- photos_from_json(lapply(c("a", "b", "c"), fake_photo))

  expect_equal(as.character(photo[2:3]), c("b", "c"))
  expect_equal(as.character(rev(photo)), c("c", "b", "a"))
  expect_equal(as.character(vctrs::vec_c(photo[3], photo[1])), c("c", "a"))
  expect_equal(
    as.character(unique(vctrs::vec_c(photo, photo))),
    c("a", "b", "c")
  )
  expect_true(
    photo[1] == photos_from_json(list(fake_photo("a", name = "Other")))
  )
  expect_equal(vctrs::vec_ptype_abbr(photo), "unsplash")
})

test_that("photographs print without requests", {
  httr2::local_mocked_responses(function(req) stop("No request expected"))
  photo <- photos_from_json(lapply(c("a", "b"), fake_photo))

  expect_snapshot({
    photo
    photo[0]
    format(photo)
  })
})

test_that("the tibble has the same columns, with or without results", {
  some <- photos_tibble(photos_from_json(list(fake_photo("a"))))
  none <- photos_tibble(photos_from_json(list()))

  expect_equal(nrow(none), 0)
  expect_identical(vctrs::vec_ptype(some), vctrs::vec_ptype(none))
  expect_equal(
    names(some),
    c(
      "photo",
      "photographer",
      "aspect_ratio",
      "description",
      "created_at",
      "width",
      "height",
      "color",
      "sponsor"
    )
  )
  expect_equal(some$aspect_ratio, 1.5)
})

test_that("sponsored photographs name their sponsor, others have NA", {
  photo <- photos_from_json(list(fake_photo("a"), fake_sponsored_photo("b")))
  expect_equal(vctrs::field(photo, "sponsor"), c(NA, "Fake Brand"))
  expect_equal(
    vctrs::field(photo, "photographer"),
    c("Photographer a", "Photographer b")
  )

  photos <- photos_tibble(photo)
  expect_equal(photos$sponsor, c(NA, "Fake Brand"))
})

test_that("description falls back to the alternative text", {
  photo <- fake_photo("a")
  photo$description <- NULL
  out <- photos_tibble(photos_from_json(list(photo)))
  expect_equal(out$description, "Alternative text of a")
})

test_that("the photo column survives dplyr verbs", {
  skip_if_not_installed("dplyr")
  photos <- photos_tibble(photos_from_json(lapply(
    c("a", "b", "c"),
    fake_photo
  )))

  out <- dplyr::arrange(photos, dplyr::desc(as.character(photo)))
  expect_equal(as.character(out$photo), c("c", "b", "a"))
  expect_s3_class(out, "iconographe_photos")

  out <- dplyr::filter(photos, as.character(photo) != "b")
  expect_equal(as.character(out$photo), c("a", "c"))
  expect_s3_class(out, "iconographe_photos")

  out <- dplyr::bind_rows(photos[1, ], photos[3, ])
  expect_s3_class(out, "iconographe_photos")
  expect_s3_class(out$photo, "unsplash_photo")
  expect_equal(as.character(out$photo), c("a", "c"))

  out <- vctrs::vec_rbind(photos[1, ], tibble::as_tibble(photos[2, ]))
  expect_equal(as.character(out$photo), c("a", "b"))
})

test_that("search results print the columns that help to choose", {
  photos <- photos_tibble(photos_from_json(lapply(c("a", "b"), fake_photo)))
  expect_snapshot(print(photos, width = 100))

  # A sponsored photograph shows the sponsor column.
  sponsored <- photos_tibble(photos_from_json(list(
    fake_photo("a"),
    fake_sponsored_photo("b")
  )))
  expect_snapshot(print(sponsored, width = 100))

  # Columns the user adds show, and so do quiet columns they select.
  skip_if_not_installed("dplyr")
  scored <- dplyr::mutate(photos, score = c(2, 1))
  expect_snapshot(print(scored, width = 100))
  expect_snapshot(print(dplyr::select(photos, photo, width), width = 100))
})
