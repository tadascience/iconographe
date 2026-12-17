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

# search results print as a tibble

    Code
      print(photos, width = 100)
    Output
      # A tibble: 2 x 10
        photo      id    photographer   sponsor width height aspect_ratio color  
        <unsplash> <chr> <chr>          <chr>   <int>  <int>        <dbl> <chr>  
      1 a          a     Photographer a <NA>     6000   4000          1.5 #60544D
      2 b          b     Photographer b <NA>     6000   4000          1.5 #60544D
        description      created_at         
        <chr>            <dttm>             
      1 Description of a 2024-05-03 15:00:28
      2 Description of b 2024-05-03 15:00:28

