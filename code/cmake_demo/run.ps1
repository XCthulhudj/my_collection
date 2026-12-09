$dir_build = ".\build"
$dir_bin = ".\bin"

if(test-path $dir_build){
    rm build -recurse -force
}

if(test-path $dir_bin){
    rm bin -recurse -force
}

if(test-path ".\lib"){
    rm lib -recurse -force
}


mkdir build; mkdir bin; mkdir lib
cd build
cmake -G "MinGW Makefiles" ..
mingw32-make
cd ..