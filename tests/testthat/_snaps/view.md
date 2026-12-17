# only photographs and valid ids can be viewed

    Code
      unsplash_view(1)
    Condition
      Error in `unsplash_view()`:
      ! `photo` must be Unsplash photographs or their ids, not a number.
      i Use the photo column of `unsplash_search()`.
    Code
      unsplash_view("../me")
    Condition
      Error in `unsplash_view()`:
      ! "../me" is not the id of a photograph.
    Code
      unsplash_view(NA_character_)
    Condition
      Error in `unsplash_view()`:
      ! NA is not the id of a photograph.
    Code
      unsplash_view(character())
    Condition
      Error in `unsplash_view()`:
      ! `photo` must have at least one photograph.

# links keep the columns aligned, and printing does not warn

    Code
      writeLines(cli::ansi_strip(lines))
    Output
      # A tibble: 2 × 9
        photo      photographer      aspect_ratio description        
        <unsplash> <chr>                    <dbl> <chr>              
      1 a          Photographer a             1.5 Description of a   
      2 bbbb       Photographer bbbb          1.5 Description of bbbb
        created_at         
        <dttm>             
      1 2024-05-03 15:00:28
      2 2024-05-03 15:00:28
      # Also: width, height, color, sponsor

