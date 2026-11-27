function g++ --wraps g++ --description "g++ with C++26 by default"
    command g++ -std=gnu++26 $argv
end
