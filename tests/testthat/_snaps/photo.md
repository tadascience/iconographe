# photographs print without requests

    Code
      photo
    Output
      <unsplash_photo[2]>
      [1] a by Photographer a
      [2] b by Photographer b
    Code
      photo[0]
    Output
      <unsplash_photo[0]>
    Code
      format(photo)
    Output
      [1] "a" "b"

# search results print the columns that help to choose

    Code
      print(photos, width = 100)
    Output
      # A tibble: 2 × 9
        photo      photographer   aspect_ratio description      created_at         
        <unsplash> <chr>                 <dbl> <chr>            <dttm>             
      1 a          Photographer a          1.5 Description of a 2024-05-03 15:00:28
      2 b          Photographer b          1.5 Description of b 2024-05-03 15:00:28
      # Also: width, height, color, sponsor

---

    Code
      print(sponsored, width = 100)
    Output
      # A tibble: 2 × 9
        photo      photographer   aspect_ratio description      created_at         
        <unsplash> <chr>                 <dbl> <chr>            <dttm>             
      1 a          Photographer a          1.5 Description of a 2024-05-03 15:00:28
      2 b          Photographer b          1.5 Description of b 2024-05-03 15:00:28
        sponsor   
        <chr>     
      1 <NA>      
      2 Fake Brand
      # Also: width, height, color

---

    Code
      print(scored, width = 100)
    Output
      # A tibble: 2 × 10
        photo      photographer   aspect_ratio description      created_at         
        <unsplash> <chr>                 <dbl> <chr>            <dttm>             
      1 a          Photographer a          1.5 Description of a 2024-05-03 15:00:28
      2 b          Photographer b          1.5 Description of b 2024-05-03 15:00:28
        score
        <dbl>
      1     2
      2     1
      # Also: width, height, color, sponsor

---

    Code
      print(dplyr::select(photos, photo, width), width = 100)
    Output
      # A tibble: 2 × 2
        photo      width
        <unsplash> <int>
      1 a           6000
      2 b           6000

